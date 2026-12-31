class_name IndonesiaModels
extends Reference
## Houses of the wider archipelago and of the modern Indonesian city; the
## Javanese ones are in ModelLibrary. Fronts face +Z.

const TEAK = Color("7a4a2a")
const TEAK_DARK = Color("4f2f1c")
const TEAK_LIGHT = Color("a87443")
const STONE = Color("a9a59b")
const GOLD = Color("d9a441")
const PARAS = Color("b9b3a6")
const WHITE = Color("f6f2e8")
const GLASS = Color("4f8796")
const CONCRETE = Color("c6c3ba")


## False when the id is not part of this collection.
static func build(model_id: String, k, tint: Color):
	match model_id:
		"rumah_gadang": _rumah_gadang(k, tint)
		"tongkonan": _tongkonan(k, tint)
		"rumah_bali": _rumah_bali(k, tint)
		"ruko": _ruko(k, tint)
		"gedung_modern": _gedung_modern(k, tint)
		_: return false
	return true


## Saddle roof with its ridge along X, swept up at both ends. `eave` and
## `ridge` are half length, height in the middle and rise at the ends.
static func _saddle(k, middle: Vector3, depth: float, eave: Vector3, ridge: Vector3, color: Color, steps: int, gable: Color):
	for i in steps:
		var a = lerp(-1.0, 1.0, float(i) / steps)
		var b = lerp(-1.0, 1.0, float(i + 1) / steps)
		for side in [-1.0, 1.0]:
			for course in 2:
				var low = course * 0.5
				var strip: Array = [_on_saddle(a, low, side, depth, eave, ridge), _on_saddle(b, low, side, depth, eave, ridge),
						_on_saddle(b, low + 0.5, side, depth, eave, ridge), _on_saddle(a, low + 0.5, side, depth, eave, ridge)]
				for j in 4:
					strip[j] += middle
				k.face(strip, middle + Vector3(0, -20, 0), color if (i + course) % 2 else color.darkened(0.09))
				k.face(strip, middle + Vector3(0, 60, 0), color.darkened(0.45))
	for end in [-1.0, 1.0]:
		var wall: Array = [middle + _on_saddle(end * 0.93, 0.0, -1.0, depth, eave, ridge), middle + _on_saddle(end * 0.93, 0.0, 1.0, depth, eave, ridge),
				middle + _on_saddle(end * 0.93, 0.97, 1.0, depth, eave, ridge)]
		k.face(wall, middle + Vector3(0, eave.y, 0), gable)
		k.face(wall, middle + Vector3(end * 40.0, eave.y, 0), gable.darkened(0.3))


static func _on_saddle(t: float, up: float, side: float, depth: float, eave: Vector3, ridge: Vector3):
	var lift = pow(abs(t), 2.3)
	# The slope hangs through a little, as thatch does.
	var bent = up - 0.09 * sin(up * PI)
	return Vector3(t * lerp(eave.x, ridge.x, up), lerp(eave.y + eave.z * lift, ridge.y + ridge.z * lift, bent),
			side * depth * lerp(1.0, 0.03, up))


## Pointed end of a gonjong roof.
static func _gonjong(k, tip: Vector3, lean: Vector3, color: Color):
	k.beam(tip - lean * 0.4 - Vector3.UP * 0.2, tip + lean + Vector3.UP * 0.75, 0.16, color.darkened(0.2))
	k.beam(tip + lean + Vector3.UP * 0.7, tip + lean * 1.25 + Vector3.UP * 1.35, 0.07, GOLD)
	for i in 2:
		k.blob(tip + lean * (1.0 + 0.12 * i) + Vector3.UP * (0.78 + 0.26 * i), Vector3.ONE * (0.11 - 0.03 * i), GOLD)


## Rumah Gadang of the Minangkabau: walls that lean outward, covered with
## painted carving, and gonjong roofs like buffalo horns.
static func _rumah_gadang(k, roof: Color):
	var FLOOR: float = 1.3
	var RED = Color("9c3a2b")
	var DARK = Color("3b2a22")
	for x in [-4.4, -2.2, 0.0, 2.2, 4.4]:
		for z in [-2.7, -0.9, 0.9]:
			k.box(Vector3(x, 0, z), Vector3(0.34, 0.16, 0.34), STONE)
			k.box(Vector3(x, 0.16, z), Vector3(0.22, FLOOR - 0.2, 0.22), TEAK_DARK)
	k.box(Vector3(0, FLOOR - 0.16, -0.9), Vector3(9.5, 0.18, 4.0), DARK)
	# Slatted skirt between the posts.
	for i in 24:
		k.box(Vector3(-4.6 + i * 0.4, 0.2, 1.0), Vector3(0.1, FLOOR - 0.36, 0.05), TEAK)
	k.frustum(Vector3(0, FLOOR, -0.9), Vector2(9.4, 3.9), Vector2(10.2, 4.3), 2.3, RED, true)
	k.solids.append(AABB(Vector3(-4.8, 0, -2.95), Vector3(9.6, FLOOR + 2.3, 4.05)))
	# Carved panels in rows: roots, leaves and flowers in red, gold, green, black.
	var paints: Array = [GOLD, Color("2f6b4f"), Color("d9702f"), WHITE, Color("27405f")]
	for i in 11:
		var x = -4.5 + i * 0.9
		k.beam(Vector3(x * 0.99, FLOOR, 1.07), Vector3(x * 1.07, FLOOR + 2.3, 1.27), 0.1, DARK)
	for row in 3:
		var y = FLOOR + 0.12 + row * 0.82
		var out = 1.08 + row * 0.07
		k.box(Vector3(0, y - 0.1, out), Vector3(9.5 + row * 0.25, 0.09, 0.1), GOLD)
		for i in 10:
			var x = (-4.05 + i * 0.9) * (1.0 + row * 0.028)
			if row < 2 and i in [4, 5]:
				continue
			if row == 1 and i in [1, 3, 6, 8]:
				k.box(Vector3(x, y - 0.02, out + 0.02), Vector3(0.68, 0.72, 0.08), GOLD)
				for side in [-1.0, 1.0]:
					k.box(Vector3(x + side * 0.15, y + 0.04, out + 0.05), Vector3(0.26, 0.6, 0.07), MeshKit.window(TEAK_DARK))
				continue
			var paint: Color = paints[(i * 2 + row) % paints.size()]
			for part in [[Vector2(0, 0.31), 0.24], [Vector2(-0.24, 0.12), 0.13], [Vector2(0.24, 0.12), 0.13], [Vector2(-0.24, 0.5), 0.13], [Vector2(0.24, 0.5), 0.13]]:
				var at: Vector2 = part[0]
				var s: float = part[1]
				var diamond: Array = [Vector3(x + at.x - s, y + at.y, out + 0.07), Vector3(x + at.x, y + at.y - s, out + 0.07),
						Vector3(x + at.x + s, y + at.y, out + 0.07), Vector3(x + at.x, y + at.y + s, out + 0.07)]
				k.face(diamond, Vector3.ZERO, paint if s > 0.2 else paints[(i + row + 1) % paints.size()])
	# Woven bamboo at the sides and back.
	for side in [-1.0, 1.0]:
		for i in 7:
			k.beam(Vector3(side * 4.72, FLOOR, -2.6 + i * 0.56), Vector3(side * 5.12, FLOOR + 2.3, -2.7 + i * 0.6), 0.07, DARK)
	# Porch with its own gonjong and the stairs.
	k.box(Vector3(0, FLOOR - 0.16, 1.9), Vector3(2.3, 0.18, 1.7), TEAK, true)
	k.box(Vector3(0, FLOOR, 1.16), Vector3(1.3, 1.8, 0.1), GOLD)
	k.box(Vector3(0, FLOOR, 1.21), Vector3(1.05, 1.66, 0.08), TEAK_DARK)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.05, 0, 2.65), Vector3(0.18, FLOOR + 1.95, 0.18), RED, true)
		k.box(Vector3(side * 1.05, FLOOR + 0.5, 1.95), Vector3(0.08, 0.1, 1.4), GOLD)
		k.box(Vector3(side * 1.05, FLOOR, 1.95), Vector3(0.05, 0.5, 1.4), Color("2f6b4f"))
	for i in 4:
		k.box(Vector3(0, 0, 2.88 + i * 0.26), Vector3(1.4, FLOOR - 0.27 * (i + 1), 0.27), STONE, true)

	k.xf = Transform(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0, 1.75))
	_saddle(k, Vector3(0, 0, 0), 1.5, Vector3(1.35, FLOOR + 1.75, 0.15), Vector3(1.55, 4.5, 1.25), roof, 8, RED)
	_gonjong(k, Vector3(1.5, 5.6, 0), Vector3(0.16, 0, 0), roof)
	k.xf = Transform.IDENTITY
	_saddle(k, Vector3(0, 0, -0.9), 2.75, Vector3(5.4, FLOOR + 2.1, 0.55), Vector3(5.75, 5.3, 2.1), roof, 14, RED)
	_saddle(k, Vector3(0, 0, -0.9), 1.95, Vector3(3.1, FLOOR + 3.2, 0.7), Vector3(3.5, 6.1, 2.2), roof.lightened(0.05), 12, RED)
	for side in [-1.0, 1.0]:
		_gonjong(k, Vector3(side * 5.68, 7.25, -0.9), Vector3(side * 0.2, 0, 0), roof)
		_gonjong(k, Vector3(side * 3.45, 8.15, -0.9), Vector3(side * 0.18, 0, 0), roof)


## Tongkonan of the Toraja: a boat-shaped roof far over both ends, carved
## walls and buffalo horns along the front post.
static func _tongkonan(k, roof: Color):
	var FLOOR: float = 1.7
	var BLACK = Color("2a2220")
	var RED = Color("9e3d28")
	var YELLOW = Color("e0a93a")
	for x in [-1.35, 0.0, 1.35]:
		for z in [-2.6, -1.3, 0.0, 1.3, 2.6]:
			k.box(Vector3(x, 0, z), Vector3(0.4, 0.18, 0.4), STONE)
			k.box(Vector3(x, 0.18, z), Vector3(0.28, FLOOR - 0.2, 0.28), TEAK_DARK)
	for z in [-2.6, 0.0, 2.6]:
		k.box(Vector3(0, 0.75, z), Vector3(3.3, 0.18, 0.12), TEAK)
	k.box(Vector3(0, FLOOR - 0.1, 0), Vector3(3.5, 0.22, 6.0), BLACK)
	k.box(Vector3(0, FLOOR + 0.1, 0), Vector3(3.2, 1.9, 5.7), RED)
	k.solids.append(AABB(Vector3(-1.75, 0, -3.0), Vector3(3.5, FLOOR + 2.0, 6.0)))
	# Pa'ssura carving: bands of squares in the four Toraja colours.
	var paints: Array = [YELLOW, WHITE, BLACK]
	for end in [-1.0, 1.0]:
		for row in 3:
			for i in 5:
				if row < 2 and i == 2:
					continue
				var at = Vector3(-1.24 + i * 0.62, FLOOR + 0.18 + row * 0.62, end * 2.86)
				k.box(at, Vector3(0.52, 0.52, 0.06), BLACK if (i + row) % 2 else YELLOW)
				k.box(at + Vector3(0, 0.1, end * 0.02), Vector3(0.32, 0.32, 0.06), paints[(i + row) % 3] if (i + row) % 2 else RED)
				k.box(at + Vector3(0, 0.19, end * 0.04), Vector3(0.14, 0.14, 0.06), WHITE)
	k.box(Vector3(0, FLOOR + 0.14, 2.88), Vector3(0.62, 1.2, 0.08), MeshKit.window(BLACK))
	for side in [-1.0, 1.0]:
		for i in 8:
			var at = Vector3(side * 1.61, FLOOR + 0.2, -2.45 + i * 0.7)
			k.box(at, Vector3(0.06, 0.75, 0.58), BLACK if i % 2 else YELLOW)
			k.box(at + Vector3(side * 0.02, 0.16, 0), Vector3(0.06, 0.42, 0.3), RED if i % 2 else BLACK)
			k.box(at + Vector3(0, 0.95, 0), Vector3(0.06, 0.6, 0.5), MeshKit.window(TEAK_DARK) if i in [2, 5] else (YELLOW if i % 2 else WHITE))
	# Roof with its ridge from front to back.
	k.xf = Transform(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO)
	_saddle(k, Vector3.ZERO, 2.35, Vector3(3.5, FLOOR + 1.75, 0.8), Vector3(5.7, 5.2, 2.5), roof, 14, RED)
	k.xf = Transform.IDENTITY
	for end in [-1.0, 1.0]:
		# Gable boards under the overhang, and the post that carries it.
		for i in 3:
			k.box(Vector3(0, 3.95 + i * 0.55, end * (3.32 + i * 0.32)), Vector3(2.3 - i * 0.65, 0.42, 0.08), [YELLOW, BLACK, WHITE][i])
		k.box(Vector3(0, 0, end * 4.45), Vector3(0.3, 6.15, 0.3), RED, true)
	for i in 6:
		var y = 1.3 + i * 0.52
		for side in [-1.0, 1.0]:
			k.beam(Vector3(0, y, 4.66), Vector3(side * (0.62 - i * 0.03), y + 0.12, 4.72), 0.11, Color("4a4038"))
			k.beam(Vector3(side * (0.6 - i * 0.03), y + 0.1, 4.72), Vector3(side * (0.72 - i * 0.03), y + 0.42, 4.74), 0.07, Color("8a7d6c"))
	# Buffalo head, the kabongo', above the door.
	k.frustum(Vector3(0, 3.35, 3.05), Vector2(0.2, 0.24), Vector2(0.44, 0.3), 0.5, BLACK, true, true)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 0.18, 3.78, 3.08), Vector3(side * 0.75, 3.95, 3.12), 0.1, WHITE)
		k.beam(Vector3(side * 0.73, 3.93, 3.12), Vector3(side * 0.82, 4.3, 3.12), 0.07, WHITE)
	# Ladder at the side of the front.
	for i in 5:
		k.box(Vector3(-0.95, 0.25 + i * 0.32, 3.55 - i * 0.12), Vector3(0.7, 0.08, 0.16), TEAK_LIGHT)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(-0.95 + side * 0.36, 0, 3.68), Vector3(-0.95 + side * 0.36, FLOOR + 0.1, 3.02), 0.09, TEAK)


## Balinese house compound: a walled court with its gate, the closed bale meten,
## an open bale and the family shrine in the corner.
static func _rumah_bali(k, roof: Color):
	var BRICK = Color("b45a3c")
	k.box(Vector3.ZERO, Vector3(11.6, 0.12, 11.6), Color("c9b48f"))
	for part in [[Vector3(0, 0, -5.6), Vector3(11.6, 1.5, 0.4)], [Vector3(-5.6, 0, 0), Vector3(0.4, 1.5, 10.8)], [Vector3(5.6, 0, 0), Vector3(0.4, 1.5, 10.8)],
			[Vector3(-3.55, 0, 5.6), Vector3(4.5, 1.5, 0.4)], [Vector3(3.55, 0, 5.6), Vector3(4.5, 1.5, 0.4)]]:
		var at: Vector3 = part[0]
		var size: Vector3 = part[1]
		k.box(at, size, BRICK, true)
		k.box(at, Vector3(size.x + 0.08, 0.3, size.z + 0.08), PARAS)
		k.box(at + Vector3.UP * size.y, Vector3(size.x + 0.16, 0.16, size.z + 0.16), PARAS)
	for x in [-5.6, 5.6]:
		for z in [-5.6, 5.6]:
			k.box(Vector3(x, 0, z), Vector3(0.62, 1.8, 0.62), PARAS)
			k.frustum(Vector3(x, 1.8, z), Vector2(0.7, 0.7), Vector2(0.1, 0.1), 0.5, BRICK)

	# Angkul-angkul, the gate.
	for side in [-1.0, 1.0]:
		var x = side * 1.02
		k.box(Vector3(x, 0, 5.55), Vector3(0.75, 2.4, 0.9), BRICK, true)
		for y in [0.0, 1.1, 2.2]:
			k.box(Vector3(x, y, 5.55), Vector3(0.87, 0.24, 1.02), PARAS)
		k.box(Vector3(x, 0.55, 6.0), Vector3(0.3, 0.4, 0.08), GOLD)
		k.beam(Vector3(x, 2.44, 5.55), Vector3(x + side * 0.55, 2.95, 5.55), 0.2, PARAS)
	k.box(Vector3(0, 2.2, 5.55), Vector3(1.4, 0.24, 0.8), PARAS)
	k.roof_tier(Vector3(0, 2.42, 5.55), Vector2(2.7, 1.5), Vector2(1.0, 0.3), 0.75, roof, 3)
	k.frustum(Vector3(0, 3.17, 5.55), Vector2(0.5, 0.3), Vector2(0.06, 0.06), 0.5, PARAS)

	# Bale meten on its high plinth.
	k.box(Vector3(-1.3, 0, -3.2), Vector3(6.4, 0.75, 3.9), BRICK, true)
	k.box(Vector3(-1.3, 0.75, -3.2), Vector3(6.6, 0.14, 4.1), PARAS, true)
	k.box(Vector3(-1.3, 0.89, -3.6), Vector3(5.6, 2.1, 2.6), BRICK, true)
	for x in [-4.1, -2.7, 0.1, 1.5]:
		k.box(Vector3(x, 0.89, -2.28), Vector3(0.26, 2.1, 0.14), PARAS)
	k.box(Vector3(-1.3, 0.89, -2.27), Vector3(1.3, 1.9, 0.14), GOLD)
	for side in [-1.0, 1.0]:
		k.box(Vector3(-1.3 + side * 0.28, 0.93, -2.22), Vector3(0.5, 1.72, 0.12), TEAK_DARK)
		k.box(Vector3(-1.3 + side * 2.1, 1.5, -2.26), Vector3(0.75, 0.95, 0.12), MeshKit.window(TEAK_DARK))
	for x in [-4.2, -2.4, -0.2, 1.6]:
		_post(k, Vector3(x, 0.89, -1.45), 2.0)
	for i in 3:
		k.box(Vector3(-1.3, 0, -1.02 + i * 0.28), Vector3(1.5, 0.66 - i * 0.22, 0.3), PARAS, true)
	k.roof_tier(Vector3(-1.3, 2.9, -3.2), Vector2(7.4, 4.8), Vector2(3.0, 0.3), 2.1, roof, 6)
	k.box(Vector3(-1.3, 4.98, -3.2), Vector3(3.2, 0.16, 0.36), PARAS)
	k.frustum(Vector3(-1.3, 5.1, -3.2), Vector2(0.36, 0.36), Vector2(0.06, 0.06), 0.6, PARAS)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(-1.3 + side * 1.55, 5.05, -3.2), Vector3(-1.3 + side * 1.95, 5.5, -3.2), 0.16, PARAS)

	# Open bale to sit together.
	k.box(Vector3(-3.4, 0, 2.6), Vector3(3.2, 0.5, 3.2), BRICK, true)
	k.box(Vector3(-3.4, 0.5, 2.6), Vector3(3.34, 0.12, 3.34), PARAS)
	for x in [-4.6, -2.2]:
		for z in [1.4, 3.8]:
			_post(k, Vector3(x, 0.62, z), 1.75)
	k.box(Vector3(-3.4, 1.0, 2.3), Vector3(2.4, 0.1, 1.8), TEAK_LIGHT)
	k.roof_tier(Vector3(-3.4, 2.32, 2.6), Vector2(4.1, 4.1), Vector2(0.4, 0.4), 1.7, Color("6f5f46"), 5)
	k.frustum(Vector3(-3.4, 4.0, 2.6), Vector2(0.4, 0.4), Vector2(0.06, 0.06), 0.5, PARAS)
	# Sanggah, the family shrine, and a frangipani tree.
	for z in [-4.4, -2.9]:
		k.box(Vector3(4.2, 0, z), Vector3(0.9, 0.5, 0.9), PARAS, true)
		k.box(Vector3(4.2, 0.5, z), Vector3(0.6, 0.8, 0.6), BRICK)
		k.box(Vector3(4.2, 1.3, z), Vector3(0.8, 0.14, 0.8), PARAS)
		k.box(Vector3(4.2, 1.44, z), Vector3(0.44, 0.5, 0.44), GOLD)
		k.frustum(Vector3(4.2, 1.9, z), Vector2(1.1, 1.1), Vector2(0.12, 0.12), 0.75, Color("3a322c"), true, true)
	k.beam(Vector3(3.7, 0, 2.9), Vector3(3.8, 1.5, 2.9), 0.26, Color("8d7a66"))
	for i in 5:
		var a = TAU * i / 5.0
		var tip = Vector3(3.8 + cos(a) * 0.9, 2.3, 2.9 + sin(a) * 0.9)
		k.beam(Vector3(3.8, 1.4, 2.9), tip, 0.14, Color("8d7a66"))
		k.blob(tip + Vector3.UP * 0.2, Vector3(0.62, 0.38, 0.62), MeshKit.foliage(Color("4f9a4a")), 0.15, i)
		k.blob(tip + Vector3.UP * 0.55, Vector3.ONE * 0.13, Color("fff3c9"))


static func _post(k, base: Vector3, height: float):
	k.box(base, Vector3(0.3, 0.22, 0.3), PARAS)
	k.box(base, Vector3(0.17, height, 0.17), TEAK)
	k.box(base + Vector3.UP * (height - 0.22), Vector3(0.32, 0.14, 0.32), GOLD)
	k.solids.append(AABB(base - Vector3(0.12, 0, 0.12), Vector3(0.24, height, 0.24)))


## Ruko: shop below, home above, as along every Indonesian main street.
static func _ruko(k, paint: Color):
	k.box(Vector3(0, 0, 0), Vector3(3.96, 0.16, 7.8), CONCRETE)
	k.box(Vector3(0, 0.16, -0.7), Vector3(3.9, 8.4, 6.2), WHITE, true)
	# Shop with a half open rolling door.
	k.box(Vector3(0, 0.16, 2.42), Vector3(3.3, 2.3, 0.08), MeshKit.window(Color("6c5a48")))
	for i in 5:
		k.box(Vector3(0, 1.62 + i * 0.16, 2.46), Vector3(3.3, 0.13, 0.08), Color("9aa3a6") if i % 2 else Color("b4bcbe"))
	for i in 3:
		k.box(Vector3(-1.0 + i, 0.16, 2.5), Vector3(0.8, 0.6, 0.3), [Color("c8402f"), Color("e0a93a"), Color("3f7f6b")][i])
	k.box(Vector3(0, 2.62, 3.05), Vector3(3.9, 0.14, 1.4), paint)
	k.box(Vector3(0, 2.76, 2.6), Vector3(3.7, 0.72, 0.14), paint.darkened(0.15))
	for i in 6:
		k.box(Vector3(-1.3 + i * 0.5, 2.98, 2.68), Vector3(0.3, 0.28, 0.06), MeshKit.lamp(Color("fff1c9")))
	for level in 2:
		var y = 3.75 + level * 2.4
		k.box(Vector3(0, y, 2.42), Vector3(3.9, 0.2, 0.1), paint)
		for side in [-1.0, 1.0]:
			k.box(Vector3(side * 0.95, y + 0.45, 2.42), Vector3(1.5, 1.35, 0.08), Color("5a5f62"))
			k.box(Vector3(side * 0.95, y + 0.52, 2.45), Vector3(1.36, 1.2, 0.08), MeshKit.window(GLASS) if (level + int(side)) % 2 else GLASS)
			k.box(Vector3(side * 0.95, y + 0.52, -3.82), Vector3(1.2, 1.1, 0.08), GLASS)
		k.box(Vector3(0, y + 0.2, 2.85), Vector3(3.7, 0.1, 0.8), CONCRETE)
		k.box(Vector3(0, y + 0.3, 3.22), Vector3(3.7, 0.42, 0.05), paint)
	k.box(Vector3(1.45, 5.0, 2.62), Vector3(0.6, 0.42, 0.3), Color("dfe3e2"))
	k.box(Vector3(0, 8.56, 2.3), Vector3(3.96, 0.7, 0.24), paint)
	k.box(Vector3(0, 8.56, -0.9), Vector3(3.5, 0.1, 5.8), CONCRETE.darkened(0.15))
	# Orange water tank on the roof.
	k.cylinder(Vector3(0.9, 8.66, -2.4), 0.6, 0.6, 1.0, 10, Color("e07a2f"))
	k.cylinder(Vector3(0.9, 9.66, -2.4), 0.6, 0.18, 0.22, 10, Color("c9692a"))


## Office tower of a modern Indonesian city: chamfered glass, sun shades and a
## podium whose screen repeats the kawung batik pattern.
static func _gedung_modern(k, frame: Color):
	k.box(Vector3.ZERO, Vector3(9.6, 0.2, 9.6), CONCRETE)
	k.box(Vector3(0, 0.2, 0), Vector3(8.4, 3.2, 8.4), WHITE, true)
	for turn in 4:
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), Vector3.ZERO)
		k.box(Vector3(0, 0.35, 4.2), Vector3(7.6, 1.2, 0.08), MeshKit.window(GLASS))
		for i in 7:
			for row in 2:
				var at = Vector3(-3.3 + i * 1.1, 2.0 + row * 0.75, 4.24)
				for leaf in 4:
					var a = PI * 0.25 + leaf * PI * 0.5
					var out = Vector3(cos(a), sin(a), 0)
					var across = Vector3(-out.y, out.x, 0)
					var petal: Array = [at + out * 0.05, at + out * 0.24 + across * 0.11, at + out * 0.43, at + out * 0.24 - across * 0.11]
					k.face(petal, Vector3.ZERO, frame.darkened(0.1))
	k.xf = Transform.IDENTITY
	k.box(Vector3(0, 0.2, 4.28), Vector3(1.8, 1.7, 0.1), Color("2f4c58"))
	k.box(Vector3(0, 1.95, 4.4), Vector3(3.0, 0.14, 0.8), frame)
	# Shaft: an octagon that narrows twice.
	var y: float = 3.4
	for part in [[3.3, 8, 0], [2.85, 6, 8], [2.35, 4, 14]]:
		for i in part[1]:
			i = int(i)
			var radius: float = part[0]
			_octagon(k, Vector3(0, y, 0), radius, 0.86, GLASS.lightened(0.04 * (i % 3)), int(part[2]) + i)
			_octagon(k, Vector3(0, y + 0.86, 0), radius + 0.12, 0.2, frame, -1)
			y += 1.06
	k.solids.append(AABB(Vector3(-3.1, 3.4, -3.1), Vector3(6.2, y - 3.4, 6.2)))
	k.box(Vector3(0, y, 0), Vector3(2.6, 0.9, 2.6), frame.lightened(0.1))
	for x in [-1.0, 1.0]:
		k.beam(Vector3(x, y, 0), Vector3(x * 0.15, y + 3.6, 0), 0.16, WHITE)
	k.blob(Vector3(0, y + 3.7, 0), Vector3.ONE * 0.15, MeshKit.lamp(Color("ff5a4a")))


static func _octagon(k, base: Vector3, radius: float, height: float, color: Color, windows: int):
	var lower: Array = []
	var upper: Array = []
	for i in 8:
		var wide = 0.42 if i % 2 else -0.42
		var a = (i / 2) * PI * 0.5
		var dir = Vector3(cos(a), 0, sin(a)) + Vector3(-sin(a), 0, cos(a)) * wide * 1.6
		lower.append(base + dir * radius)
		upper.append(base + dir * radius + Vector3.UP * height)
	for i in 8:
		var j = (i + 1) % 8
		var side: Array = [lower[i], lower[j], upper[j], upper[i]]
		k.face(side, base + Vector3.UP * height * 0.5, MeshKit.window(color) if windows >= 0 and (windows * 3 + i * 5) % 7 < 3 else color)
	k.face(upper, base, color)
	k.face(lower, base + Vector3.UP * height, color.darkened(0.3))
