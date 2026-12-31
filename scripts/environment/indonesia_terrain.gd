class_name IndonesiaTerrain
extends CountryTerrain
## Tropical island: village plain, terraced sawah to the west, a volcano to the
## north, a modern city to the north-west, forest and a river to the east and a
## beach with a pier to the south.

const VOLCANO = Vector2(8, -64)
const VOLCANO_RADIUS = 33.0
const TERRACE_START = -44.0
const TERRACE_WIDTH = 6.0

## The river runs from the slopes of the volcano to the southern beach.
const RIVER_COURSE = [Vector2(33, -55), Vector2(39, -46), Vector2(45, -38), Vector2(48.5, -24),
		Vector2(47, -8), Vector2(49, 8), Vector2(47, 24), Vector2(49, 36), Vector2(48, 50)]
## In real coordinates, unlike the places above.
const CITY = Rect2(-108, -128, 78, 26)
const PIER = Rect2(-17.6, 31.5, 3.2, 24.5)

var _noise = OpenSimplexNoise.new()


func _init():
	_noise.seed = 17
	_noise.period = 1.0 / 0.06
	_noise.octaves = 5
	_plan_river(RIVER_COURSE)


func _land(real_x: float, real_z: float):
	var bumps = _noise.get_noise_2d(real_x, real_z)
	var at = small(real_x, real_z)
	var x = at.x
	var z = at.y
	# How far outside the flat village plain this point is.
	var outside = max(abs(x) - 42.0, abs(z + 1.0) - 31.0)
	var h = max(bumps + 0.2, 0.0) * 1.6 * smoothstep(0.0, 10.0, outside)

	h = lerp(h, _terrace_level(x), _terrace_mask(x, z))

	var d = Vector2(x, z).distance_to(VOLCANO) / VOLCANO_RADIUS
	if d < 1.0:
		var cone = 27.0 * pow(1.0 - d, 1.35)
		h += min(cone, 22.0 - (cone - 22.0) * 1.2) + bumps * 2.0 * smoothstep(0.0, 0.3, 1.0 - d)

	h = lerp(h, 0.5, _city_mask(real_x, real_z))
	h -= smoothstep(30.0, 56.0, z) * 3.2
	var edge = pow(pow(abs(x) / 98.0, 4.0) + pow(abs(z) / 89.0, 4.0), 0.25)
	return lerp(h, -5.0, smoothstep(0.86, 1.0, edge + bumps * 0.03))


func _city_mask(x: float, z: float):
	var out = (Vector2(x, z) - CITY.get_center()).abs() - CITY.size * 0.5
	return smoothstep(5.0, 0.0, max(out.x, out.y))


func _terrace_mask(x: float, z: float):
	return smoothstep(TERRACE_START + 2.0, TERRACE_START, x) * smoothstep(33.0, 27.0, abs(z + 2.0))


func _terrace_level(x: float):
	var t = max(TERRACE_START - x, 0.0) / TERRACE_WIDTH
	return min(floor(t) + smoothstep(0.66, 1.0, fmod(t, 1.0)), 6.0) * 1.1


func _is_paddy(x: float, z: float):
	if _terrace_mask(x, z) < 1.0 or x < -80.0:
		return false
	var t = (TERRACE_START - x) / TERRACE_WIDTH
	return fmod(t, 1.0) < 0.66 and abs(wrapf(z, -7.0, 7.0)) < 6.0


func _color(real: Vector3, steepness: float):
	var tone = _noise.get_noise_2d(real.x * 3.0, real.z * 3.0) * 0.05
	var at = small(real.x, real.z)
	var p = Vector3(at.x, real.y, at.y)
	if Vector2(p.x, p.z).distance_to(VOLCANO) < VOLCANO_RADIUS:
		if p.y > 16.0:
			return Color("6e625c").lightened(tone + 0.03)
		if p.y > 9.0:
			return Color("7a7a52").lightened(tone + 0.03)
		if p.y > 1.0:
			return Color("4c8a45").lightened(tone + 0.03)
	if _river_near(real.x, real.z).x < 2.6:
		return Color("b7ab86").lightened(tone + 0.02)
	if p.y < -0.35:
		return Color("ecd9a4").lightened(tone + 0.05)
	if _terrace_mask(p.x, p.z) > 0.5 and p.x > -82.0:
		return Color("8a6d46") if steepness > 0.03 else Color("9cbf4a").lightened(tone + 0.05)
	return Color("7cbb58").lightened(tone + 0.05)


func _build_scenery():
	var rng = RandomNumberGenerator.new()
	rng.seed = 5
	_build_paddies(rng)
	_build_river()
	_build_pier(PIER)
	_build_city(rng)

	var palms: Array = []
	while palms.size() < 64:
		_try_place(palms, rng, Rect2(-80, 32, 160, 16), -0.45, 1.5)
	_scatter(ModelLibrary.get_model("coconut_palm", ModelLibrary.LEAF).mesh, palms, true)

	var trees: Array = []
	while trees.size() < 90:
		_try_place(trees, rng, Rect2(45, -60, 40, 88), 0.0, 9.0)
	while trees.size() < 170:
		_try_place(trees, rng, Rect2(-60, -76, 130, 42), 0.0, 9.0)
	_scatter(ModelLibrary.get_model("banyan", Color("3f8a48")).mesh, trees, true)


func _try_place(into: Array, rng, area: Rect2, min_height: float, max_height: float):
	area = wide_rect(area)
	var x = area.position.x + rng.randf() * area.size.x
	var z = area.position.y + rng.randf() * area.size.y
	var y = height_at(x, z)
	if y < min_height or y > max_height or _terrace_mask(small(x, z).x, small(x, z).y) > 0.0 or _city_mask(x, z) > 0.0 \
			or _river_near(x, z).x < 4.5 or PIER.grow(2.0).has_point(Vector2(x, z)) or _is_dock(x, z):
		return
	var turned = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35))
	into.append(Transform(turned, Vector3(x, y - 0.1, z)))


## Offices and rows of ruko in the distance; they cannot be edited.
func _build_city(rng):
	var paints: Array = [Color("d8d2c4"), Color("b4c4ca"), Color("c9b29a"), Color("a9bcc4"), Color("dfe2de")]
	var kit = MeshKit.new()
	for row in 3:
		for column in 12:
			var at = Vector3(CITY.position.x + 3.5 + column * 6.2 + rng.randf_range(-0.6, 0.6), 0.0, CITY.position.y + 4.0 + row * 9.0 + rng.randf_range(-0.8, 0.8))
			at.y = height_at(at.x, at.z) - 0.3
			var half = Vector2(rng.randf_range(1.6, 2.4), rng.randf_range(1.6, 2.4))
			# Low houses in front, offices behind.
			var tall = rng.randf_range(5.0, 7.5) if row == 2 else rng.randf_range(11.0, 17.0) + (1 - row) * 5.0
			MalaysiaModels.tower(kit, at, half, tall, paints[(row * 2 + column) % paints.size()], row * 12 + column)
			var box = BoxShape.new()
			box.extents = (Vector3(half.x * 2.0, tall, half.y * 2.0)) * 0.5
			var shape = CollisionShape.new()
			shape.shape = box
			shape.translation = at + Vector3.UP * tall * 0.5
			add_child(shape)
	var node = MeshInstance.new()
	node.mesh = kit.commit()
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _build_paddies(rng):
	var water = MeshKit.new()
	var tufts: Array = []
	for step in 6:
		var x = TERRACE_START - step * TERRACE_WIDTH - 1.7
		for row in 3:
			var z = -14.0 + row * 14.0
			if not _is_paddy(x, z):
				continue
			var y = _terrace_level(x)
			water.box(Vector3(x - WIDER, y - 0.1, z), Vector3(3.0, 0.16, 11.0), Color("7fb7b0"))
			for i in 4:
				for j in 14:
					var at = Vector3(x - WIDER - 1.15 + i * 0.76, y + 0.02, z - 5.0 + j * 0.77)
					var turned = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.2))
					tufts.append(Transform(turned, at))
	var node = MeshInstance.new()
	node.mesh = water.commit()
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)

	var rice = MeshKit.new()
	for i in 3:
		var a = TAU * i / 3.0
		var dir = Vector3(cos(a), 0, sin(a))
		rice.beam(Vector3.ZERO, dir * 0.18 + Vector3.UP * 0.55, 0.06, Color("8fc23f") if i else Color("c9c24e"))
	_scatter(rice.commit(), tufts, false)
