class_name MalaysiaTerrain
extends CountryTerrain
## Kampung and town on a flat plain. Limestone hills and more kampung houses to
## the west beyond the river, rainforest hills to the east, a modern skyline to
## the north-east and a beach with a jetty to the south.

## Limestone hills: x, z, radius, height.
const HILLS = [Quat(-66, -48, 14, 23), Quat(-47, -66, 11, 18), Quat(-82, -28, 10, 15),
		Quat(-30, -73, 9, 13), Quat(-79, -62, 10, 17)]
const RIDGE = Vector2(82, -6)
## These two in real coordinates, unlike the hills.
const CITY = Rect2(22, -130, 102, 32)
const RIVER_COURSE = [Vector2(-10, -64), Vector2(-20, -52), Vector2(-34, -43), Vector2(-46, -31),
		Vector2(-49, -14), Vector2(-47, 2), Vector2(-49, 18), Vector2(-47, 34), Vector2(-49, 50)]
const JETTY = Rect2(14.4, 31.5, 3.2, 24.5)
const KAMPUNG = [Vector3(-101, 0, -13), Vector3(-104, 0, 3), Vector3(-100, 0, 18)]

var _noise = OpenSimplexNoise.new()


func _init():
	_noise.seed = 41
	_noise.period = 1.0 / 0.06
	_noise.octaves = 5
	_plan_river(RIVER_COURSE)


func _land(real_x: float, real_z: float):
	var bumps = _noise.get_noise_2d(real_x, real_z)
	var at = small(real_x, real_z)
	var x = at.x
	var z = at.y
	var outside = max(abs(x) - 42.0, abs(z + 1.0) - 31.0)
	var h = max(bumps + 0.2, 0.0) * 1.5 * smoothstep(0.0, 10.0, outside)
	var ridge = Vector2((x - RIDGE.x) / 30.0, (z - RIDGE.y) / 44.0).length()
	h += 11.0 * smoothstep(1.0, 0.0, ridge) * (1.0 + bumps * 0.5)
	h = lerp(h, 0.5, _city_mask(real_x, real_z))
	for site in KAMPUNG:
		h = lerp(h, 0.35, smoothstep(9.0, 6.0, Vector2(real_x - site.x, real_z - site.z).length()))
	h -= smoothstep(30.0, 56.0, z) * 3.2
	var edge = pow(pow(abs(x) / 98.0, 4.0) + pow(abs(z) / 89.0, 4.0), 0.25)
	h = lerp(h, -5.0, smoothstep(0.86, 1.0, edge + bumps * 0.03))
	# Karst towers: sheer sides under a rounded top.
	for hill in HILLS:
		var d = Vector2(x - hill.x, z - hill.y).length() / hill.z + bumps * 0.12
		if d < 1.0:
			h = max(h, hill.w * smoothstep(1.0, 0.62, d) * (0.82 + 0.18 * (1.0 - d)) + bumps * 2.0)
	return h


func _city_mask(x: float, z: float):
	var middle = CITY.get_center()
	var out = max(abs(x - middle.x) - CITY.size.x * 0.5, abs(z - middle.y) - CITY.size.y * 0.5)
	return smoothstep(5.0, 0.0, out)


func _color(real: Vector3, steepness: float):
	var tone = _noise.get_noise_2d(real.x * 3.0, real.z * 3.0) * 0.05
	var at = small(real.x, real.z)
	var p = Vector3(at.x, real.y, at.y)
	for hill in HILLS:
		if Vector2(p.x - hill.x, p.z - hill.y).length() < hill.z * 1.15 and p.y > 0.9:
			return Color("cfc8b4").lightened(tone) if steepness > 0.3 else Color("3f8245").lightened(tone + 0.03)
	if _river_near(real.x, real.z).x < 2.6:
		return Color("a8946a").lightened(tone + 0.02)
	if p.y < -0.35:
		return Color("f1e3ba").lightened(tone + 0.05)
	if _city_mask(real.x, real.z) > 0.6:
		return Color("8fae7c").lightened(tone + 0.03)
	if p.y > 2.0:
		return Color("3f8a45").lightened(tone + 0.03)
	return Color("68b257").lightened(tone + 0.05)


func _build_scenery():
	var rng = RandomNumberGenerator.new()
	rng.seed = 9
	_build_river()
	_build_pier(JETTY)
	_build_skyline(rng)
	var home = ModelLibrary.get_model("rumah_kampung", Color("c98f5a"))
	for site in KAMPUNG:
		_place_solid(home, Transform(Basis(Vector3.UP, PI * 0.5), Vector3(site.x, height_at(site.x, site.z), site.z)))

	var palms: Array = []
	while palms.size() < 70:
		_try_place(palms, rng, Rect2(-80, 32, 160, 16), -0.45, 1.5)
	while palms.size() < 88:
		_try_place(palms, rng, Rect2(-74, -24, 22, 54), 0.0, 1.5)
	_scatter(ModelLibrary.get_model("coconut_palm", ModelLibrary.LEAF).mesh, palms, true)

	var trees: Array = []
	while trees.size() < 110:
		_try_place(trees, rng, Rect2(46, -38, 42, 66), 0.0, 14.0)
	while trees.size() < 190:
		_try_place(trees, rng, Rect2(-88, -78, 106, 46), 0.0, 25.0)
	_scatter(ModelLibrary.get_model("jungle_tree", Color("2f7d42")).mesh, trees, true)


func _try_place(into: Array, rng, area: Rect2, min_height: float, max_height: float):
	area = wide_rect(area)
	var x = area.position.x + rng.randf() * area.size.x
	var z = area.position.y + rng.randf() * area.size.y
	var y = height_at(x, z)
	var slope = max(abs(height_at(x + 1.0, z) - height_at(x - 1.0, z)), abs(height_at(x, z + 1.0) - height_at(x, z - 1.0)))
	if y < min_height or y > max_height or slope > 2.2 or _city_mask(x, z) > 0.0 \
			or _river_near(x, z).x < 4.5 or JETTY.grow(2.0).has_point(Vector2(x, z)) or _is_dock(x, z):
		return
	for site in KAMPUNG:
		if Vector2(x - site.x, z - site.z).length() < 7.5:
			return
	var turned = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.35))
	into.append(Transform(turned, Vector3(x, y - 0.1, z)))


func _place_solid(model, at: Transform):
	var node = MeshInstance.new()
	node.mesh = model.mesh
	node.transform = at
	add_child(node)
	for solid in model.solids:
		var box = BoxShape.new()
		box.extents = (solid.size) * 0.5
		var shape = CollisionShape.new()
		shape.shape = box
		shape.transform = at * Transform(Basis.IDENTITY, solid.get_center())
		add_child(shape)


## Ordinary offices and flats in the distance. The national landmark is not
## here: it will be a separate object that the player places.
func _build_skyline(rng):
	var paints: Array = [Color("b9c6cc"), Color("dcd6c8"), Color("9fb2bb"), Color("c9b9a4"), Color("a9bdb4"), Color("d3dade")]
	var kit = MeshKit.new()
	for row in 3:
		for column in 13:
			var at = Vector3(CITY.position.x + 4.0 + column * 7.7 + rng.randf_range(-0.7, 0.7), 0.0, CITY.position.y + 5.0 + row * 10.5 + rng.randf_range(-1.0, 1.0))
			at.y = height_at(at.x, at.z) - 0.3
			var half = Vector2(rng.randf_range(1.9, 2.8), rng.randf_range(1.9, 2.8))
			var tall = rng.randf_range(9.0, 15.0) + (2 - row) * 4.5
			var paint: Color = paints[(row * 3 + column) % paints.size()]
			MalaysiaModels.tower(kit, at, half, tall, paint, row * 13 + column)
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
