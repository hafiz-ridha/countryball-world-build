class_name MalaysiaModels
extends Reference
## Models of the Malaysian collection, built like those in ModelLibrary.
## Fronts face +Z.

const CREAM = Color("f4ead2")
const WHITE = Color("f8f5ec")
const BRICK = Color("c4714c")
const BRICK_DARK = Color("a2573a")
const COPPER = Color("5f8f7c")
const GLASS = Color("4d7c93")
const DARK_GLASS = Color("35566b")
const CONCRETE = Color("c3c2bb")
const STEEL = Color("9aa5ab")
const TEAK = Color("7a4a2a")
const TEAK_DARK = Color("4f2f1c")
const TEAK_LIGHT = Color("a87443")
const STONE = Color("a9a59b")
const GOLD = Color("d9a441")
## Height of the raised guideway deck.
const DECK = 3.5


## False when the id is not part of this collection.
static func build(model_id: String, k, tint: Color):
	match model_id:
		"rumah_kampung": _rumah_kampung(k, tint)
		"rumah_negeri": _rumah_negeri(k, tint)
		"wakaf": _wakaf(k, tint)
		"shophouse": _shophouse(k, tint)
		"colonial": _colonial(k, tint)
		"office_tower": _office_tower(k, tint)
		"apartment": _apartment(k, tint)
		"mamak": _mamak(k, tint)
		"pentas": _pentas(k, tint)
		"wau": _wau_stand(k, tint)
		"hibiscus": _hibiscus(k, tint)
		"rain_tree": _rain_tree(k, tint)
		"jungle_tree": _jungle_tree(k, tint)
		"flagpole_my": _flagpole(k)
		"guideway": _guideway(k, true)
		"guideway_span": _guideway(k, false)
		"raised_station": _raised_station(k, tint)
		_: return false
	return true


## Rumah Melayu with a bumbung panjang: raised on stilts, tall louvred windows,
## a covered serambi in front and concrete steps.
static func _rumah_kampung(k, wall: Color):
	var FLOOR: float = 1.35
	var roof = Color("7d4a35")
	for x in [-3.5, -1.2, 1.2, 3.5]:
		for z in [-3.4, -1.2, 1.0]:
			_stilt(k, Vector3(x, 0, z), FLOOR)
	for x in [-2.1, 2.1]:
		_stilt(k, Vector3(x, 0, 2.6), FLOOR)
	k.box(Vector3(0, FLOOR - 0.18, -1.2), Vector3(7.6, 0.18, 4.9), TEAK_DARK)
	k.box(Vector3(0, FLOOR, -1.2), Vector3(7.3, 2.3, 4.6), wall, true)
	for i in 25:
		k.box(Vector3(-3.6 + i * 0.3, FLOOR, 1.105), Vector3(0.03, 2.3, 0.03), wall.darkened(0.18))
	k.box(Vector3(0, FLOOR, 1.12), Vector3(7.36, 0.14, 0.06), WHITE)
	k.box(Vector3(0, FLOOR + 2.1, 1.12), Vector3(7.36, 0.2, 0.06), WHITE)
	for x in [-2.9, 2.9]:
		_louvres(k, Vector3(x, FLOOR + 0.35, 1.13), 1.0, 1.55)
	for side in [-1.0, 1.0]:
		for z in [-2.3, -0.2]:
			k.box(Vector3(side * 3.68, FLOOR + 0.35, z), Vector3(0.08, 1.55, 1.0), WHITE)
			k.box(Vector3(side * 3.7, FLOOR + 0.42, z), Vector3(0.08, 1.4, 0.8), MeshKit.window(TEAK))

	# Serambi: floor, carved railing, posts and door.
	k.box(Vector3(0, FLOOR - 0.18, 2.0), Vector3(4.9, 0.2, 1.8), TEAK, true)
	k.box(Vector3(0, FLOOR, 1.13), Vector3(1.3, 1.95, 0.08), WHITE)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.29, FLOOR + 0.05, 1.17), Vector3(0.54, 1.8, 0.08), TEAK_LIGHT)
		k.box(Vector3(side * 2.3, FLOOR, 2.75), Vector3(0.16, 2.0, 0.16), WHITE)
		k.box(Vector3(side * 1.5, FLOOR + 0.62, 2.8), Vector3(1.6, 0.08, 0.08), WHITE)
		k.box(Vector3(side * 2.36, FLOOR + 0.62, 2.0), Vector3(0.08, 0.08, 1.6), WHITE)
		for i in 5:
			k.box(Vector3(side * (0.85 + i * 0.32), FLOOR, 2.8), Vector3(0.13, 0.62, 0.05), wall.lightened(0.25) if i % 2 else GOLD)
			k.box(Vector3(side * 2.36, FLOOR, 1.35 + i * 0.32), Vector3(0.05, 0.62, 0.13), wall.lightened(0.25) if i % 2 else GOLD)
	for i in 4:
		k.box(Vector3(0, 0, 3.02 + i * 0.26), Vector3(1.5, FLOOR - 0.27 * (i + 1), 0.27), CREAM if i % 2 else Color("d9a58c"), true)

	_gable_roof(k, Vector3(0, FLOOR + 2.0, 2.0), Vector2(5.4, 2.6), 0.95, roof.lightened(0.05), 3)
	_gable_roof(k, Vector3(0, FLOOR + 2.3, -1.2), Vector2(8.6, 5.7), 2.3, roof, 6)


static func _stilt(k, base: Vector3, height: float):
	k.frustum(base, Vector2(0.44, 0.44), Vector2(0.32, 0.32), 0.24, STONE, true)
	k.box(base + Vector3.UP * 0.24, Vector3(0.2, height - 0.24, 0.2), TEAK_DARK)
	k.solids.append(AABB(base - Vector3(0.18, 0, 0.18), Vector3(0.36, height - 0.02, 0.36)))


## Shuttered window facing +Z; `base` is the middle of its lower edge.
static func _louvres(k, base: Vector3, width: float, height: float):
	k.box(base, Vector3(width, height, 0.08), WHITE)
	k.box(base + Vector3(0, 0.07, 0.02), Vector3(width - 0.16, height - 0.14, 0.08), MeshKit.window(TEAK_DARK))
	for side in [-1.0, 1.0]:
		for i in 7:
			k.box(base + Vector3(side * width * 0.21, 0.1 + i * (height - 0.24) / 7.0, 0.05), Vector3(width * 0.36, (height - 0.24) / 12.0, 0.08), TEAK)


## Long gable roof with its ridge along X. The gable ends carry a tebar layar,
## the carved rising-sun screen, and crossed barge boards.
static func _gable_roof(k, base: Vector3, size: Vector2, height: float, color: Color, courses: int):
	for i in courses:
		var a = float(i) / courses
		var b = float(i + 1) / courses
		k.frustum(base + Vector3.UP * height * a, Vector2(size.x, lerp(size.y, 0.12, a)), Vector2(size.x, lerp(size.y, 0.12, b)),
				height / courses, color if i % 2 == 0 else color.darkened(0.1), true, i == 0)
	for side in [-1.0, 1.0]:
		var x = side * size.x * 0.5
		var foot = base + Vector3(x + side * 0.02, 0.0, 0.0)
		var screen: Array = [foot + Vector3(0, 0.05, -size.y * 0.4), foot + Vector3(0, 0.05, size.y * 0.4), foot + Vector3(0, height * 0.84, 0)]
		k.face(screen, base, TEAK_LIGHT)
		for i in 5:
			var angle = PI * (i + 1) / 6.0
			var reach = height * (0.72 - 0.16 * abs(i - 2.0))
			k.beam(foot + Vector3(side * 0.03, 0.08, 0), foot + Vector3(side * 0.03, 0.08 + sin(angle) * reach, cos(angle) * reach), 0.06, WHITE)
		for z in [-1.0, 1.0]:
			k.beam(foot + Vector3(0, 0, z * size.y * 0.5), foot + Vector3(0, height + 0.22, -z * 0.18), 0.13, WHITE)
	k.box(base + Vector3.UP * height, Vector3(size.x, 0.1, 0.22), color.darkened(0.3))


## Rumah Negeri Sembilan: the long ridge sweeps up like buffalo horns.
static func _rumah_negeri(k, wall: Color):
	var FLOOR: float = 1.35
	var STEPS: int = 12
	var roof = Color("5a4336")
	for x in [-3.6, -1.2, 1.2, 3.6]:
		for z in [-2.6, -0.4, 2.1]:
			_stilt(k, Vector3(x, 0, z), FLOOR)
	k.box(Vector3(0, FLOOR - 0.18, -0.25), Vector3(8.0, 0.2, 5.5), TEAK_DARK, true)
	k.box(Vector3(0, FLOOR, -0.9), Vector3(7.6, 2.0, 4.0), wall, true)
	for i in 9:
		k.box(Vector3(-3.76 + i * 0.94, FLOOR, 1.12), Vector3(0.1, 2.0, 0.08), TEAK_DARK)
	for x in [-2.82, -1.88, 1.88, 2.82]:
		k.box(Vector3(x, FLOOR + 0.5, 1.12), Vector3(0.7, 1.1, 0.07), GOLD)
		k.box(Vector3(x, FLOOR + 0.58, 1.14), Vector3(0.54, 0.94, 0.07), MeshKit.window(TEAK_DARK))
	k.box(Vector3(0, FLOOR, 1.13), Vector3(1.5, 1.8, 0.08), GOLD)
	k.box(Vector3(0, FLOOR, 1.16), Vector3(1.2, 1.65, 0.08), TEAK_LIGHT)
	# Open verandah with carved panels.
	for x in [-3.8, -1.3, 1.3, 3.8]:
		k.box(Vector3(x, FLOOR, 2.35), Vector3(0.15, 1.9, 0.15), TEAK_DARK)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 2.55, FLOOR + 0.55, 2.38), Vector3(2.5, 0.08, 0.1), TEAK_DARK)
		for i in 6:
			k.box(Vector3(side * (1.55 + i * 0.4), FLOOR, 2.38), Vector3(0.24, 0.55, 0.05), GOLD if i % 2 else TEAK_LIGHT)
	for i in 4:
		k.box(Vector3(0, 0, 2.62 + i * 0.27), Vector3(1.6, FLOOR - 0.27 * (i + 1), 0.28), STONE, true)

	# Roof: each strip follows the curve of the ridge.
	for i in STEPS:
		var x0 = lerp(-4.7, 4.7, float(i) / STEPS)
		var x1 = lerp(-4.7, 4.7, float(i + 1) / STEPS)
		var shade = roof if i % 2 else roof.darkened(0.1)
		for side in [-1.0, 1.0]:
			var strip: Array = [_horn(x0, 0.0, side), _horn(x1, 0.0, side), _horn(x1, 1.0, side), _horn(x0, 1.0, side)]
			k.face(strip, Vector3(0, 0, -0.25), shade)
			k.face(strip, Vector3(0, 30, -0.25), roof.darkened(0.4))
	for end in [-1.0, 1.0]:
		var gable: Array = [_horn(end * 4.35, 0.0, -1.0), _horn(end * 4.35, 0.0, 1.0), _horn(end * 4.35, 1.0, 1.0)]
		k.face(gable, Vector3(0, 4, -0.25), TEAK_LIGHT)
		k.face(gable, Vector3(end * 20, 4, -0.25), TEAK_DARK)
		k.beam(_horn(end * 4.7, 1.0, 1.0), _horn(end * 4.7, 1.0, 1.0) + Vector3(end * 0.22, 0.55, 0), 0.12, GOLD)


static func _horn(x: float, up: float, side: float):
	var lift = pow(abs(x) / 4.7, 2.2)
	return Vector3(x, lerp(3.15 + lift * 0.35, 5.0 + lift * 1.5, up), -0.25 + side * lerp(3.35, 0.03, up))


## Wakaf: a roadside shelter to rest in, with a two-tier roof.
static func _wakaf(k, roof: Color):
	k.box(Vector3.ZERO, Vector3(3.6, 0.14, 3.6), STONE)
	k.box(Vector3(0, 0.14, 0), Vector3(3.2, 0.36, 3.2), TEAK, true)
	k.box(Vector3(0, 0.5, 0), Vector3(3.3, 0.05, 3.3), TEAK_LIGHT)
	for x in [-1.45, 1.45]:
		for z in [-1.45, 1.45]:
			k.box(Vector3(x, 0.14, z), Vector3(0.17, 2.4, 0.17), TEAK_DARK, true)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.45, 0.95, 0), Vector3(0.06, 0.08, 2.8), TEAK_LIGHT)
		for i in 7:
			k.box(Vector3(side * 1.45, 0.55, -1.2 + i * 0.4), Vector3(0.04, 0.4, 0.1), TEAK_LIGHT)
	k.roof_tier(Vector3(0, 2.45, 0), Vector2(3.95, 3.95), Vector2(2.0, 2.0), 0.7, roof, 3)
	k.box(Vector3(0, 3.1, 0), Vector3(1.7, 0.3, 1.7), TEAK_DARK)
	k.roof_tier(Vector3(0, 3.35, 0), Vector2(2.2, 2.2), Vector2(0.1, 0.1), 1.0, roof, 4)
	k.frustum(Vector3(0, 4.3, 0), Vector2(0.2, 0.2), Vector2(0.03, 0.03), 0.5, GOLD)
	k.blob(Vector3(0, 2.25, 0), Vector3(0.14, 0.17, 0.14), MeshKit.lamp(Color("ffe9a8")))


## Rumah kedai: shops below, home above, joined into rows by the covered
## five-foot way.
static func _shophouse(k, paint: Color):
	var trim = WHITE
	k.box(Vector3(0, 0, 0), Vector3(4, 0.12, 7.8), CONCRETE)
	k.box(Vector3(0, 0.12, -0.85), Vector3(4, 2.6, 6.1), paint.lightened(0.1), true)
	k.box(Vector3(0, 2.72, 0), Vector3(4, 2.6, 7.8), paint, true)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.82, 0.12, 3.7), Vector3(0.34, 2.6, 0.34), trim, true)
		k.box(Vector3(side * 1.82, 0.12, 3.72), Vector3(0.42, 0.3, 0.36), paint.darkened(0.25))
		k.box(Vector3(side * 1.9, 2.72, 3.86), Vector3(0.2, 2.6, 0.12), trim)
	_arch(k, Vector3(0, 2.2, 3.84), 3.3, 0.5, trim)
	# Shop front with folding doors, goods and a signboard.
	k.box(Vector3(0, 0.12, 2.22), Vector3(3.5, 2.1, 0.06), TEAK_DARK)
	k.box(Vector3(0, 0.2, 2.25), Vector3(1.5, 1.9, 0.06), MeshKit.window(Color("8a6a4a")))
	for i in 8:
		if i < 2 or i > 5:
			k.box(Vector3(-1.5 + i * 0.428, 0.2, 2.27), Vector3(0.38, 1.9, 0.06), paint.darkened(0.35))
	k.box(Vector3(-1.2, 0.12, 2.6), Vector3(0.8, 0.5, 0.5), TEAK_LIGHT, true)
	for i in 4:
		k.blob(Vector3(-1.45 + i * 0.17, 0.7, 2.6), Vector3(0.11, 0.1, 0.13), [Color("e2432f"), Color("f0a62c"), Color("5fa044")][i % 3])
	k.box(Vector3(0, 2.62, 3.95), Vector3(3.0, 0.5, 0.08), Color("8f2a26"))
	k.box(Vector3(0, 2.7, 3.97), Vector3(2.7, 0.34, 0.08), GOLD)
	for i in 5:
		k.box(Vector3(-1.0 + i * 0.5, 2.77, 4.0), Vector3(0.24, 0.2, 0.04), Color("8f2a26"))
	k.blob(Vector3(1.2, 2.05, 3.2), Vector3(0.18, 0.2, 0.18), MeshKit.lamp(Color("ff7a4a")))
	k.blob(Vector3(-1.2, 2.05, 3.2), Vector3(0.18, 0.2, 0.18), MeshKit.lamp(Color("ff7a4a")))
	# Upper floor: three louvred windows under arched fanlights.
	for i in 3:
		var x = -1.15 + i * 1.15
		_louvres(k, Vector3(x, 3.35, 3.9), 0.8, 1.2)
		_arch(k, Vector3(x, 4.56, 3.93), 0.8, 0.3, trim)
	k.box(Vector3(0, 3.2, 3.94), Vector3(3.7, 0.1, 0.1), trim)
	k.box(Vector3(0, 5.2, 3.92), Vector3(4, 0.16, 0.14), trim)
	# Parapet with a small pediment, tiled roof behind it.
	k.box(Vector3(0, 5.32, 3.75), Vector3(4, 0.5, 0.24), paint.lightened(0.12))
	k.frustum(Vector3(0, 5.82, 3.75), Vector2(2.0, 0.24), Vector2(0.7, 0.24), 0.42, trim, true)
	var roof = Color("b0593c")
	for i in 4:
		k.frustum(Vector3(0, 5.32 + i * 0.32, -0.15), Vector2(4, lerp(7.5, 0.3, i / 4.0)), Vector2(4, lerp(7.5, 0.3, (i + 1) / 4.0)), 0.32,
				roof if i % 2 else roof.darkened(0.1), i == 3)


## Half disc facing +Z on top of `base`.
static func _arch(k, base: Vector3, width: float, height: float, color: Color):
	var points: Array = []
	for i in 9:
		var a = PI * i / 8.0
		points.append(base + Vector3(cos(a) * width * 0.5, sin(a) * height, 0))
	k.face(points, base + Vector3.BACK * -5.0, color)


## Colonial government offices in the Moorish style of old Kuala Lumpur: striped
## brick, arcades, a clock tower and copper domes. Not a national landmark.
static func _colonial(k, brick: Color):
	k.box(Vector3.ZERO, Vector3(13.8, 0.25, 7.6), STONE)
	k.box(Vector3(0, 0.25, -0.5), Vector3(13.0, 5.2, 5.6), brick, true)
	for i in 8:
		k.box(Vector3(0, 0.6 + i * 0.62, -0.5), Vector3(13.06, 0.13, 5.66), WHITE)
	for floor_y in [0.25, 2.95]:
		for i in 10:
			if i in [4, 5]:
				continue
			var x = -5.85 + i * 1.3
			k.box(Vector3(x, floor_y + 0.1, 2.34), Vector3(0.86, 1.5, 0.08), MeshKit.window(DARK_GLASS))
			_arch(k, Vector3(x, floor_y + 1.6, 2.385), 0.86, 0.46, DARK_GLASS)
			for side in [-1.0, 1.0]:
				k.box(Vector3(x + side * 0.53, floor_y, 2.4), Vector3(0.18, 1.75, 0.2), WHITE)
			_arch(k, Vector3(x, floor_y + 1.6, 2.36), 1.24, 0.68, WHITE)
	k.box(Vector3(0, 5.45, -0.5), Vector3(13.3, 0.22, 5.9), WHITE)
	for i in 23:
		k.box(Vector3(-6.4 + i * 0.582, 5.67, 2.3), Vector3(0.3, 0.34, 0.16), brick.lightened(0.1))
		k.box(Vector3(-6.4 + i * 0.582, 5.67, -3.3), Vector3(0.3, 0.34, 0.16), brick.lightened(0.1))
	# Clock tower.
	k.box(Vector3(0, 0.25, 1.9), Vector3(2.5, 8.6, 2.5), brick, true)
	for i in 13:
		k.box(Vector3(0, 0.7 + i * 0.62, 1.9), Vector3(2.56, 0.13, 2.56), WHITE)
	k.box(Vector3(0, 0.25, 3.13), Vector3(1.3, 1.9, 0.1), TEAK_DARK)
	_arch(k, Vector3(0, 2.15, 3.185), 1.3, 0.7, TEAK_DARK)
	k.box(Vector3(0, 6.3, 1.9), Vector3(2.7, 2.3, 2.7), WHITE)
	for turn in 4:
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), Vector3(0, 7.45, 1.9)) * Transform(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 1.36))
		k.cylinder(Vector3.ZERO, 0.88, 0.88, 0.06, 16, BRICK_DARK)
		k.cylinder(Vector3(0, 0.05, 0), 0.76, 0.76, 0.05, 16, MeshKit.lamp(Color("fff6dc")))
		k.box(Vector3(0, 0.09, -0.24), Vector3(0.08, 0.04, 0.5), TEAK_DARK)
		k.box(Vector3(0.17, 0.09, 0), Vector3(0.36, 0.04, 0.08), TEAK_DARK)
		k.xf = Transform.IDENTITY
	k.box(Vector3(0, 8.85, 1.9), Vector3(2.9, 0.22, 2.9), WHITE)
	for x in [-1.15, 1.15]:
		for z in [-1.15, 1.15]:
			_dome(k, Vector3(x, 9.05, 1.9 + z), 0.28, COPPER)
	k.cylinder(Vector3(0, 9.05, 1.9), 0.95, 0.95, 0.9, 12, brick)
	_dome(k, Vector3(0, 9.95, 1.9), 1.12, COPPER)
	# Round stair turrets at both ends.
	for side in [-1.0, 1.0]:
		var at = Vector3(side * 5.9, 0.25, 2.1)
		k.cylinder(at, 0.95, 0.95, 6.3, 12, brick)
		for i in 10:
			k.cylinder(at + Vector3.UP * (0.4 + i * 0.62), 0.98, 0.98, 0.13, 12, WHITE)
		k.cylinder(at + Vector3.UP * 6.3, 1.08, 1.08, 0.2, 12, WHITE)
		_dome(k, at + Vector3.UP * 6.5, 0.95, COPPER)
		k.solids.append(AABB(at - Vector3(0.85, 0, 0.85), Vector3(1.7, 6.3, 1.7)))


## Onion dome with a finial, standing on `base`.
static func _dome(k, base: Vector3, radius: float, color: Color):
	var profile = [[0.86, 0.0], [1.0, 0.35], [0.94, 0.7], [0.66, 1.08], [0.24, 1.42], [0.05, 1.75]]
	for i in profile.size() - 1:
		k.cylinder(base + Vector3.UP * radius * float(profile[i][1]), radius * float(profile[i][0]), radius * float(profile[i + 1][0]),
				radius * (float(profile[i + 1][1]) - float(profile[i][1])), 12, color if i % 2 else color.lightened(0.07))
	k.beam(base + Vector3.UP * radius * 1.7, base + Vector3.UP * radius * 2.15, radius * 0.08, GOLD)


## One side of a facade: a grid of panes, some of them lit at night.
static func _panes(k, half: Vector2, y: float, height: float, columns: int, seed_value: int, glass: Color, at = Vector3.ZERO):
	for turn in 4:
		var wide = half.x if turn % 2 == 0 else half.y
		var out = half.y if turn % 2 == 0 else half.x
		k.xf = Transform(Basis(Vector3.UP, turn * PI * 0.5), at)
		var step = wide * 2.0 / columns
		for i in columns:
			var x = -wide + (i + 0.5) * step
			var lit = (seed_value * 7 + turn * 5 + i * 3) % 11 < 5
			var quad: Array = [Vector3(x - step * 0.42, y, out), Vector3(x + step * 0.42, y, out),
					Vector3(x + step * 0.42, y + height, out), Vector3(x - step * 0.42, y + height, out)]
			var shade = glass.lightened(0.05 * ((i + seed_value) % 3))
			k.face(quad, Vector3.ZERO, MeshKit.window(shade) if lit else shade)
	k.xf = Transform.IDENTITY


## Simple tower for a distant skyline.
static func tower(k, at: Vector3, half: Vector2, tall: float, paint: Color, seed_value: int):
	k.box(at, Vector3(half.x * 2.0, tall, half.y * 2.0), paint)
	for i in int((tall - 1.6) / 1.9):
		_panes(k, half + Vector2(0.03, 0.03), 1.0 + i * 1.9, 1.3, 3, seed_value + i, GLASS, at)
	k.box(at + Vector3.UP * tall, Vector3(half.x * 1.2, 1.1, half.y * 1.2), paint.darkened(0.12))
	if seed_value % 3 == 0:
		k.beam(at + Vector3.UP * tall, at + Vector3.UP * (tall + 3.4), 0.14, STEEL)
		k.blob(at + Vector3.UP * (tall + 3.4), Vector3.ONE * 0.16, MeshKit.lamp(Color("ff5a4a")))


## Plain modern office tower with a set-back crown.
static func _office_tower(k, frame: Color):
	k.box(Vector3.ZERO, Vector3(7.8, 0.2, 7.8), CONCRETE)
	k.box(Vector3(0, 0.2, 0), Vector3(6.8, 2.6, 6.8), frame.darkened(0.15), true)
	_panes(k, Vector2(3.42, 3.42), 0.5, 1.9, 5, 3, GLASS)
	k.box(Vector3(0, 0.2, 3.45), Vector3(1.6, 1.9, 0.1), DARK_GLASS)
	k.box(Vector3(0, 2.2, 3.55), Vector3(2.6, 0.14, 0.6), WHITE)
	k.box(Vector3(0, 2.8, 0), Vector3(5.6, 13.2, 5.6), frame, true)
	for i in 12:
		_panes(k, Vector2(2.82, 2.82), 3.05 + i * 1.08, 0.78, 5, i, GLASS)
	k.box(Vector3(0, 16, 0), Vector3(4.2, 3.2, 4.2), frame.lightened(0.08), true)
	for i in 3:
		_panes(k, Vector2(2.12, 2.12), 16.2 + i * 1.0, 0.75, 4, i + 5, GLASS)
	k.box(Vector3(0, 19.2, 0), Vector3(4.5, 0.25, 4.5), WHITE)
	k.beam(Vector3(0, 19.4, 0), Vector3(0, 22.0, 0), 0.14, STEEL)
	k.blob(Vector3(0, 22.0, 0), Vector3.ONE * 0.13, MeshKit.lamp(Color("ff5a4a")))


## Pangsapuri: flats with balconies.
static func _apartment(k, paint: Color):
	k.box(Vector3.ZERO, Vector3(7.8, 0.2, 5.8), CONCRETE)
	k.box(Vector3(0, 0.2, -0.3), Vector3(7.0, 11.6, 4.4), paint, true)
	for x in [-3.5, 0.0, 3.5]:
		k.box(Vector3(x, 0.2, -0.3), Vector3(0.35, 11.9, 4.6), WHITE)
	k.box(Vector3(0, 0.2, 1.95), Vector3(1.5, 2.0, 0.1), DARK_GLASS)
	k.box(Vector3(0, 2.2, 2.3), Vector3(2.4, 0.14, 1.0), WHITE)
	for floor_index in 8:
		var y = 1.75 + floor_index * 1.25
		for side in [-1.0, 1.0]:
			for i in 2:
				var x = side * (0.95 + i * 1.55)
				if floor_index == 0 and i == 0:
					continue
				var lit = (floor_index * 5 + i * 3 + int(side)) % 4 < 2
				k.box(Vector3(x, y, 1.92), Vector3(0.95, 0.9, 0.05), MeshKit.window(GLASS) if lit else GLASS)
				k.box(Vector3(x, y, -2.52), Vector3(0.95, 0.8, 0.05), GLASS if lit else MeshKit.window(GLASS))
			k.box(Vector3(side * 1.75, y - 0.14, 2.3), Vector3(2.9, 0.1, 0.75), WHITE)
			k.box(Vector3(side * 1.75, y - 0.04, 2.65), Vector3(2.9, 0.36, 0.05), paint.darkened(0.22))
	k.box(Vector3(0, 11.8, -0.3), Vector3(7.4, 0.3, 4.8), WHITE)
	k.box(Vector3(1.6, 12.1, -0.8), Vector3(1.8, 0.9, 1.6), CONCRETE)
	k.cylinder(Vector3(-1.6, 12.1, -0.6), 0.6, 0.6, 1.0, 10, STEEL)


## Gerai mamak: open food stall with a counter for teh tarik and tables outside.
static func _mamak(k, cloth: Color):
	k.box(Vector3.ZERO, Vector3(5.8, 0.1, 3.8), CONCRETE)
	for x in [-2.7, 2.7]:
		k.box(Vector3(x, 0.1, -1.7), Vector3(0.1, 2.7, 0.1), STEEL, true)
		k.box(Vector3(x, 0.1, 1.7), Vector3(0.1, 2.3, 0.1), STEEL, true)
	k.box(Vector3(0, 0.1, -1.7), Vector3(5.4, 1.5, 0.08), cloth.lightened(0.15), true)
	k.box(Vector3(-0.9, 0.1, -0.7), Vector3(3.4, 0.9, 0.7), STEEL, true)
	k.box(Vector3(-0.9, 1.0, -0.7), Vector3(3.6, 0.06, 0.8), Color("e7ecee"))
	# Glasses of teh tarik, the urn and a hot plate with roti canai.
	for i in 4:
		k.cylinder(Vector3(-2.2 + i * 0.26, 1.06, -0.5), 0.08, 0.09, 0.2, 8, Color("c98a52"))
		k.cylinder(Vector3(-2.2 + i * 0.26, 1.26, -0.5), 0.09, 0.09, 0.05, 8, Color("f3e4c8"))
	k.cylinder(Vector3(-0.9, 1.06, -0.75), 0.24, 0.24, 0.55, 10, Color("c8cfd2"))
	k.cylinder(Vector3(0.2, 1.06, -0.65), 0.32, 0.32, 0.06, 12, Color("3b3d42"))
	k.cylinder(Vector3(0.2, 1.12, -0.65), 0.24, 0.24, 0.03, 10, Color("ecc77e"))
	for at in [Vector3(-1.7, 0.1, 0.9), Vector3(1.6, 0.1, 0.6)]:
		k.cylinder(at, 0.05, 0.05, 0.62, 6, STEEL)
		k.cylinder(at + Vector3.UP * 0.62, 0.5, 0.5, 0.05, 12, WHITE)
		k.solids.append(AABB(at - Vector3(0.4, 0, 0.4), Vector3(0.8, 0.67, 0.8)))
		for i in 3:
			var a = TAU * i / 3.0 + 0.4
			k.cylinder(at + Vector3(cos(a), 0, sin(a)) * 0.68, 0.17, 0.2, 0.36, 8, cloth)
	for i in 14:
		var x = -2.73 + i * 0.42
		var strip: Array = [Vector3(x - 0.21, 2.85, -1.9), Vector3(x + 0.21, 2.85, -1.9), Vector3(x + 0.21, 2.4, 1.95), Vector3(x - 0.21, 2.4, 1.95)]
		var shade = cloth if i % 2 else cloth.lightened(0.55)
		k.face(strip, Vector3(x, 0, 0), shade)
		k.face(strip, Vector3(x, 9, 0), shade.darkened(0.25))
	k.box(Vector3(0, 2.5, 1.96), Vector3(3.2, 0.5, 0.06), Color("8f2a26"))
	k.box(Vector3(0, 2.6, 1.98), Vector3(2.8, 0.3, 0.06), MeshKit.lamp(Color("ffe27a")))
	for x in [-1.7, 1.6]:
		k.box(Vector3(x, 2.35, 0.4), Vector3(0.9, 0.06, 0.1), MeshKit.lamp(Color("f4fbff")))


## Pentas: a stage dressed in songket, with a wau, kompang and caklempong.
static func _pentas(k, cloth: Color):
	k.box(Vector3.ZERO, Vector3(5.8, 0.6, 3.8), TEAK_DARK, true)
	k.box(Vector3(0, 0.6, 0), Vector3(5.8, 0.06, 3.8), cloth.darkened(0.15))
	for i in 12:
		var x = -2.64 + i * 0.48
		var swag: Array = [Vector3(x - 0.24, 0.6, 1.92), Vector3(x + 0.24, 0.6, 1.92), Vector3(x, 0.12, 1.92)]
		k.face(swag, Vector3(x, 0.3, 0), GOLD if i % 2 else cloth)
	for x in [-2.7, 2.7]:
		k.box(Vector3(x, 0.66, -1.7), Vector3(0.14, 3.0, 0.14), GOLD, true)
		k.box(Vector3(x, 0.66, 1.7), Vector3(0.14, 2.6, 0.14), GOLD, true)
	k.box(Vector3(0, 0.66, -1.72), Vector3(5.3, 2.8, 0.06), cloth)
	for row in 5:
		for i in 11:
			# Songket: small gold lozenges.
			var at = Vector3(-2.4 + i * 0.48 + (row % 2) * 0.24, 0.95 + row * 0.52, -1.68)
			var lozenge: Array = [at + Vector3(-0.07, 0, 0), at + Vector3(0, 0.1, 0), at + Vector3(0.07, 0, 0), at + Vector3(0, -0.1, 0)]
			if at.x < 2.6:
				k.face(lozenge, at + Vector3.FORWARD, GOLD)
	k.xf = Transform(Basis.IDENTITY, Vector3(0, 2.15, -1.6))
	_wau(k, Color("2f6fa8"))
	k.xf = Transform.IDENTITY
	# Sloping roof and lamps.
	for i in 10:
		var x = -2.61 + i * 0.58
		var strip: Array = [Vector3(x - 0.29, 3.75, -1.95), Vector3(x + 0.29, 3.75, -1.95), Vector3(x + 0.29, 3.25, 1.95), Vector3(x - 0.29, 3.25, 1.95)]
		k.face(strip, Vector3(x, 0, 0), WHITE if i % 2 else cloth)
		k.face(strip, Vector3(x, 9, 0), cloth.darkened(0.3))
	for i in 7:
		k.blob(Vector3(-2.4 + i * 0.8, 3.12, 1.85), Vector3(0.12, 0.14, 0.12), MeshKit.lamp(Color("ffd873") if i % 2 else Color("ff8a5a")))
	# Kompang: frame drums on low stands.
	for i in 3:
		k.xf = Transform(Basis(Vector3.RIGHT, PI * 0.32), Vector3(-2.0 + i * 0.75, 1.05, -0.7))
		k.cylinder(Vector3.ZERO, 0.3, 0.33, 0.13, 14, TEAK_LIGHT)
		k.cylinder(Vector3(0, 0.13, 0), 0.31, 0.31, 0.02, 14, Color("f3e8d0"))
		k.xf = Transform.IDENTITY
		k.box(Vector3(-2.0 + i * 0.75, 0.66, -0.8), Vector3(0.3, 0.36, 0.2), TEAK_DARK)
	# Caklempong: a rack of small gongs.
	k.box(Vector3(1.55, 0.66, -0.75), Vector3(1.9, 0.42, 0.5), TEAK)
	for i in 5:
		k.cylinder(Vector3(0.83 + i * 0.36, 1.08, -0.75), 0.16, 0.13, 0.12, 10, GOLD)
		k.cylinder(Vector3(0.83 + i * 0.36, 1.2, -0.75), 0.05, 0.04, 0.05, 6, GOLD.lightened(0.2))
	k.solids.append(AABB(Vector3(-2.4, 0.66, -1.1), Vector3(4.9, 0.6, 0.7)))


## Wau bulan, the moon kite: leaf-shaped wings over a crescent. Faces +Z around
## the origin of `k.xf`; about 1.8 m wide.
static func _wau(k, color: Color):
	for back in [-1.0, 1.0]:
		var inside = Vector3(0, 0, back * 5.0)
		var z = -back * 0.015
		var wing: Array = []
		for i in 13:
			var a = PI * i / 12.0
			wing.append(Vector3(-cos(a) * 0.9, 0.25 + sin(a) * 0.3, z))
		for i in range(11, 0, -1):
			var a = PI * i / 12.0
			wing.append(Vector3(-cos(a) * 0.9, 0.25 - sin(a) * 0.2, z))
		k.face(wing, inside, color)
		for i in 12:
			var a = PI + PI * i / 12.0
			var b = PI + PI * (i + 1) / 12.0
			var moon: Array = [_moon(a, 0.62, z), _moon(b, 0.62, z), _moon(b, _inner(b), z), _moon(a, _inner(a), z)]
			k.face(moon, inside, Color("d8322a") if i % 2 else GOLD)
		for side in [-1.0, 1.0]:
			for i in 3:
				var at = Vector3(side * (0.2 + i * 0.22), 0.28, z * 1.6)
				var petal: Array = [at + Vector3(-0.08, 0, 0), at + Vector3(0, 0.12 - i * 0.02, 0), at + Vector3(0.08, 0, 0), at + Vector3(0, -0.1, 0)]
				k.face(petal, at + inside, GOLD if i % 2 else WHITE)
	k.beam(Vector3(0, -0.98, 0), Vector3(0, 0.78, 0), 0.04, TEAK_LIGHT)
	k.beam(Vector3(-0.35, 0.72, 0), Vector3(0.35, 0.72, 0), 0.05, TEAK_LIGHT)


static func _moon(angle: float, radius: float, z: float):
	return Vector3(cos(angle) * radius, -0.32 + sin(angle) * radius, z)


static func _inner(angle: float):
	return 0.6 - abs(sin(angle)) * 0.28


static func _wau_stand(k, color: Color):
	k.box(Vector3.ZERO, Vector3(1.0, 0.16, 0.7), STONE, true)
	k.beam(Vector3(0, 0.16, -0.05), Vector3(0, 1.3, -0.05), 0.1, TEAK_DARK)
	k.solids.append(AABB(Vector3(-0.1, 0.16, -0.12), Vector3(0.2, 2.0, 0.2)))
	k.xf = Transform(Basis.IDENTITY, Vector3(0, 1.75, 0.03))
	_wau(k, color)
	k.xf = Transform.IDENTITY


## Bunga raya, the national flower.
static func _hibiscus(k, petals: Color):
	var leaf = MeshKit.foliage(Color("3f8a48"))
	k.blob(Vector3(0, 0.5, 0), Vector3(0.62, 0.55, 0.62), leaf, 0.12, 4)
	k.blob(Vector3(0.25, 0.85, 0.1), Vector3(0.42, 0.36, 0.42), leaf.lightened(0.06), 0.12, 6)
	for spot in [Vector3(0.1, 0.72, 0.58), Vector3(-0.45, 0.6, 0.38), Vector3(0.55, 0.95, 0.35), Vector3(0.2, 1.2, 0.05), Vector3(-0.5, 0.75, -0.3), Vector3(0.35, 0.7, -0.5)]:
		var out = (spot - Vector3(0, 0.5, 0)).normalized()
		var u = out.cross(Vector3.UP).normalized() * 0.13
		var v = u.cross(out).normalized() * 0.13
		for i in 5:
			var a = TAU * i / 5.0
			k.blob(spot + u * cos(a) + v * sin(a), Vector3.ONE * 0.1, petals)
		k.beam(spot, spot + out * 0.2, 0.05, Color("f6d04a"))
	k.solids.append(AABB(Vector3(-0.45, 0, -0.45), Vector3(0.9, 0.95, 0.9)))


## Pokok hujan-hujan: the wide umbrella crown that shades Malaysian streets.
static func _rain_tree(k, leaf: Color):
	leaf = MeshKit.foliage(leaf)
	var bark = Color("6b5644")
	k.cylinder(Vector3.ZERO, 0.5, 0.32, 2.1, 7, bark)
	for i in 6:
		var a = TAU * i / 6.0
		var dir = Vector3(cos(a), 0, sin(a))
		k.beam(Vector3(0, 2.0, 0), dir * 1.9 + Vector3.UP * 3.5, 0.2, bark)
		k.blob(dir * 2.0 + Vector3.UP * (3.85 + 0.12 * (i % 2)), Vector3(1.35, 0.6, 1.35), leaf.darkened(0.06 * (i % 2)), 0.1, i + 2)
	k.blob(Vector3(0, 4.25, 0), Vector3(1.9, 0.75, 1.9), leaf.lightened(0.06), 0.1, 11)
	k.solids.append(AABB(Vector3(-0.42, 0, -0.42), Vector3(0.84, 2.6, 0.84)))


## Tall rainforest tree with buttress roots.
static func _jungle_tree(k, leaf: Color):
	leaf = MeshKit.foliage(leaf)
	var bark = Color("a2937c")
	k.cylinder(Vector3.ZERO, 0.42, 0.26, 6.2, 6, bark)
	for i in 4:
		var a = TAU * i / 4.0 + 0.4
		var dir = Vector3(cos(a), 0, sin(a))
		var fin: Array = [dir * 1.05, dir * 0.2, dir * 0.25 + Vector3.UP * 1.7]
		var side = dir.cross(Vector3.UP)
		k.face(fin, side * 5.0, bark.darkened(0.12))
		k.face(fin, side * -5.0, bark.darkened(0.05))
	k.blob(Vector3(0, 7.0, 0), Vector3(1.9, 1.1, 1.9), leaf, 0.14, 3)
	k.blob(Vector3(1.0, 6.2, 0.4), Vector3(1.2, 0.7, 1.2), leaf.darkened(0.08), 0.14, 5)
	k.blob(Vector3(-0.9, 6.4, -0.5), Vector3(1.2, 0.75, 1.2), leaf.lightened(0.06), 0.14, 7)
	k.solids.append(AABB(Vector3(-0.4, 0, -0.4), Vector3(0.8, 5.0, 0.8)))


## Jalur Gemilang: fourteen stripes, crescent and fourteen-pointed star.
static func _flagpole(k):
	k.box(Vector3.ZERO, Vector3(1.4, 0.2, 1.4), STONE, true)
	k.box(Vector3(0, 0.2, 0), Vector3(0.9, 0.2, 0.9), WHITE, true)
	k.cylinder(Vector3(0, 0.4, 0), 0.06, 0.04, 5.4, 6, Color("e8e8e8"))
	k.blob(Vector3(0, 5.85, 0), Vector3.ONE * 0.1, GOLD)
	k.solids.append(AABB(Vector3(-0.1, 0.4, -0.1), Vector3(0.2, 5.4, 0.2)))
	var STRIPE: float = 0.08
	var top: float = 5.7
	for i in 14:
		k.box(Vector3(1.15, top - (i + 1) * STRIPE, 0), Vector3(2.2, STRIPE, 0.03), WHITE if i % 2 else Color("cc1b28"))
	k.box(Vector3(0.6, top - 8 * STRIPE, 0), Vector3(1.1, 8 * STRIPE, 0.036), Color("14286b"))
	var yellow = Color("ffcc14")
	for back in [-1.0, 1.0]:
		var inside = Vector3(0, 5, back * 9.0)
		var z = -back * 0.022
		var middle = Vector3(0.45, top - 4 * STRIPE, z)
		for i in 14:
			var a = lerp(0.75, TAU - 0.75, i / 14.0)
			var b = lerp(0.75, TAU - 0.75, (i + 1) / 14.0)
			var rim: Array = [middle + Vector3(cos(a), sin(a), 0) * 0.23, middle + Vector3(cos(b), sin(b), 0) * 0.23,
					middle + Vector3(0.07 + cos(b) * 0.18, sin(b) * 0.18, 0), middle + Vector3(0.07 + cos(a) * 0.18, sin(a) * 0.18, 0)]
			k.face(rim, inside, yellow)
		var star = Vector3(0.76, top - 4 * STRIPE, z)
		for i in 14:
			var a = TAU * i / 14.0
			var ray: Array = [star, star + Vector3(cos(a - 0.22), sin(a - 0.22), 0) * 0.1, star + Vector3(cos(a), sin(a), 0) * 0.2,
					star + Vector3(cos(a + 0.22), sin(a + 0.22), 0) * 0.1]
			k.face(ray, inside, yellow)


## Four metres of raised track along Z. The span has no pillar, to cross roads.
static func _guideway(k, pillar: bool):
	if pillar:
		k.box(Vector3.ZERO, Vector3(1.2, 0.15, 1.2), CONCRETE.darkened(0.12))
		k.cylinder(Vector3(0, 0.15, 0), 0.4, 0.36, DECK - 0.95, 10, CONCRETE)
		k.frustum(Vector3(0, DECK - 0.8, 0), Vector2(0.75, 0.75), Vector2(1.9, 0.9), 0.5, CONCRETE.darkened(0.06), true)
		k.solids.append(AABB(Vector3(-0.38, 0, -0.38), Vector3(0.76, DECK - 0.3, 0.76)))
	k.box(Vector3(0, DECK - 0.3, 0), Vector3(1.96, 0.3, 4), CONCRETE.lightened(0.08), true)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.94, DECK, 0), Vector3(0.1, 0.3, 4), CONCRETE)
		k.box(Vector3(side * 0.53, DECK, 0), Vector3(0.08, 0.1, 4), Color("7f8a92"))


## Raised LRT or MRT station: ticket hall below, platform and canopy above.
## The track runs along the +Z side.
static func _raised_station(k, accent: Color):
	k.box(Vector3.ZERO, Vector3(7.9, 0.12, 3.8), CONCRETE)
	k.box(Vector3(0, 0.12, 0), Vector3(4.6, DECK - 0.42, 3.0), Color("dfe5e7"), true)
	k.box(Vector3(0, 0.12, -1.52), Vector3(3.4, 2.1, 0.06), MeshKit.window(GLASS))
	k.box(Vector3(0, 0.12, -1.55), Vector3(0.08, 2.1, 0.06), STEEL)
	k.box(Vector3(0, 2.35, -1.6), Vector3(3.8, 0.55, 0.14), accent)
	k.box(Vector3(0, 2.5, -1.66), Vector3(2.6, 0.26, 0.08), MeshKit.lamp(Color("f6fbff")))
	for x in [-3.4, 3.4]:
		for z in [-1.3, 1.3]:
			k.box(Vector3(x, 0.12, z), Vector3(0.4, DECK - 0.42, 0.4), CONCRETE, true)
	k.box(Vector3(0, DECK - 0.3, 0), Vector3(7.9, 0.3, 3.9), CONCRETE.lightened(0.08), true)
	k.box(Vector3(0, DECK, 1.72), Vector3(7.9, 0.03, 0.2), Color("f2c230"))
	k.box(Vector3(0, DECK, -1.85), Vector3(7.9, 1.0, 0.08), GLASS, true)
	for x in [-3.7, -1.25, 1.25, 3.7]:
		k.box(Vector3(x, DECK, -1.6), Vector3(0.16, 2.7, 0.16), STEEL)
		k.beam(Vector3(x, DECK + 2.6, -1.6), Vector3(x, DECK + 3.05, 1.5), 0.14, STEEL)
	# Curved canopy in six strips.
	for i in 6:
		var a = i / 6.0
		var b = (i + 1) / 6.0
		var strip: Array = [_canopy(-3.95, a), _canopy(3.95, a), _canopy(3.95, b), _canopy(-3.95, b)]
		k.face(strip, Vector3(0, 0, 0), accent if i in [0, 5] else WHITE)
		k.face(strip, Vector3(0, 20, 0), Color("aeb8bd"))
	for x in [-2.4, 2.4]:
		k.box(Vector3(x, DECK, -0.9), Vector3(1.5, 0.42, 0.4), accent.darkened(0.2))
		k.box(Vector3(x, DECK + 2.62, 0), Vector3(1.8, 0.05, 0.12), MeshKit.lamp(Color("f6fbff")))


static func _canopy(x: float, t: float):
	return Vector3(x, DECK + 2.65 + sin(t * PI * 0.72) * 0.62, lerp(-1.95, 1.95, t))
