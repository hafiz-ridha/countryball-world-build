class_name SaudiTerrain
extends CountryTerrain
## A town on a gravel plain in the desert. An oasis with palm gardens and mud
## houses lies to the west, sandstone mountains to the north-west, a layered
## escarpment to the east, a modern skyline to the north-east and dunes all
## round. High dunes close the horizon, but for a bay of the Red Sea in the
## south-west with the harbour.
##
## The valley to the south stays empty on purpose. It is kept for one place
## only, and nothing can be built there.

## Everything but the mountains is in real coordinates.
const OASIS = Vector2(-104, 6)
const POOL = Vector2(9.5, 7.0)
const WATER = -0.7
const CITY = Rect2(24, -128, 98, 30)
const VALLEY = Rect2(-21, 41, 42, 34)
## Sandstone mountains: x, z, radius, height.
const HILLS = [Quat(-58, -56, 17, 21), Quat(-36, -66, 13, 15), Quat(-78, -38, 13, 16), Quat(-14, -70, 10, 10),
		Quat(-33, 62, 12, 11), Quat(34, 60, 13, 12), Quat(-44, 76, 11, 14), Quat(45, 76, 12, 14)]
## The sea begins west of x and south of z.
const BAY = Vector2(-96, 36)
const FARMS = [Vector3(-91, 0, -13), Vector3(-94, 0, 25), Vector3(-116, 0, 22)]
const ROCK = [Color("c07a4c"), Color("a9633d"), Color("cf9464"), Color("b56f46")]

var _noise = OpenSimplexNoise.new()


func _init():
	_noise.seed = 23
	_noise.period = 1.0 / 0.045
	_noise.octaves = 5


func water_points():
	var edge = PoolVector3Array()
	for i in 8:
		var a = TAU * i / 8.0
		edge.append(Vector3(OASIS.x + cos(a) * POOL.x * 0.7, WATER, OASIS.y + sin(a) * POOL.y * 0.7))
	return edge


func _land(x: float, z: float):
	var bumps = _noise.get_noise_2d(x, z)
	var at = small(x, z)
	var outside = max(abs(at.x) - 42.0, abs(at.y) - 30.0)
	# Dunes: long crests across the wind, steeper on the lee side.
	var wave = (x * 0.55 + z * 0.84) * 0.17 + bumps * 2.2
	var crest = pow(0.5 + 0.5 * sin(wave + 0.45 * sin(wave)), 1.6)
	var h = (crest * 2.6 + max(bumps, 0.0) * 1.2) * smoothstep(0.0, 14.0, outside)
	h = lerp(h, 0.4, _city_mask(x, z))
	# Escarpment of the Tuwaiq kind, in three steps.
	var scarp = smoothstep(58.0, 72.0, at.x + bumps * 7.0) * smoothstep(-44.0, -30.0, at.y) * smoothstep(50.0, 34.0, z)
	h = lerp(h, floor(scarp * 3.0 + 0.35) * 4.2 + scarp * 1.5 + bumps, smoothstep(0.02, 0.2, scarp))
	var garden = ((Vector2(x, z) - OASIS) / Vector2(20, 26)).length()
	h = lerp(h, 0.15, smoothstep(1.15, 0.85, garden))
	for farm in FARMS:
		h = lerp(h, 0.15, smoothstep(9.0, 6.5, Vector2(x - farm.x, z - farm.z).length()))
	h = lerp(h, -2.4, smoothstep(1.35, 0.7, ((Vector2(x, z) - OASIS) / POOL).length()))
	for hill in HILLS:
		var d = Vector2(at.x - hill.x, at.y - hill.y).length() / hill.z + bumps * 0.16
		if d < 1.0:
			h = max(h, hill.w * smoothstep(1.0, 0.45, d) * (0.85 + 0.3 * bumps) + 0.8 * floor(3.0 * (1.0 - d)))
	# It starts level with the ground that can be built on.
	h = lerp(h, 0.12 * clamp(_outside(Rect2(-83, -87, 166, 117), x, z) / 2.0, 0.0, 1.0), _road_mask(x, z))
	var edge = pow(pow(abs(at.x) / 98.0, 4.0) + pow(abs(at.y) / 88.0, 4.0), 0.25)
	var bay = _bay(x + bumps * 5.0, z + bumps * 5.0)
	if edge > 0.83:
		h = max(h, (8.0 + bumps * 6.0) * smoothstep(0.83, 0.93, edge) * smoothstep(-16.0, -34.0, bay))
	# Down to the beach and into the water.
	h = lerp(h, 0.15, smoothstep(-16.0, -3.0, bay))
	h = lerp(h, -4.2, smoothstep(-1.0, 13.0, bay))
	# Beyond the crest the land falls away under the plain in the distance.
	h = lerp(h, -5.0 if bay > 0.0 else -1.2, smoothstep(0.95, 1.0, edge))
	return lerp(h, 0.0, _valley_mask(x, z))


## Metres into the bay; negative on land.
func _bay(x: float, z: float):
	return min(BAY.x - x, z - BAY.y)


## A level way from the town to the harbour.
func _road_mask(x: float, z: float):
	var from = Vector2(-74, 26)
	var to = Vector2(-91, 52)
	var at = Vector2(x, z)
	var part = clamp((at - from).dot(to - from) / (to - from).length_squared(), 0.0, 1.0)
	return smoothstep(9.0, 4.0, at.distance_to(from.linear_interpolate(to, part)))


func _city_mask(x: float, z: float):
	return smoothstep(5.0, 0.0, _outside(CITY, x, z))


func _valley_mask(x: float, z: float):
	# Open to the north, so that a way leads there from the town.
	return max(smoothstep(6.0, 1.0, _outside(VALLEY, x, z)), smoothstep(5.0, 1.0, _outside(Rect2(-8, 26, 16, 20), x, z)))


func _outside(area: Rect2, x: float, z: float):
	var middle = area.get_center()
	return max(abs(x - middle.x) - area.size.x * 0.5, abs(z - middle.y) - area.size.y * 0.5)


func _beach_sand():
	return Color("f0dcae")


func _color(p: Vector3, steepness: float):
	var at = small(p.x, p.z)
	var tone = _noise.get_noise_2d(p.x * 3.0, p.z * 3.0) * 0.05
	var garden = ((Vector2(p.x, p.z) - OASIS) / Vector2(20, 24)).length()
	if garden < 1.0 and p.y > -0.45:
		return Color("8fae5a").lightened(tone + 0.02) if garden < 0.78 else Color("bcb173").lightened(tone + 0.02)
	if p.y < -0.45 and garden < 1.0:
		return Color("b99a68").lightened(tone)
	for hill in HILLS:
		if Vector2(at.x - hill.x, at.y - hill.y).length() < hill.z * 1.12 and p.y > 1.2:
			return ROCK[int(p.y / 1.7) % 4].lightened(tone + (0.05 if steepness < 0.25 else 0.0))
	if at.x > 55.0 and p.y > 2.6 and at.x < 90.0 and abs(p.z) < 46.0:
		return (ROCK[int(p.y / 1.4) % 4] if steepness > 0.12 else Color("d9b07c")).lightened(tone + 0.03)
	if _bay(p.x, p.z) > -5.0 and p.y < 0.4:
		return Color("f0dcae").lightened(tone + 0.03)
	if _city_mask(p.x, p.z) > 0.6:
		return Color("cbbd9c").lightened(tone + 0.02)
	if abs(at.x) < 42.0 and abs(at.y) < 30.0:
		return Color("dcc08c").lightened(tone + 0.03)
	return Color("e2b877").linear_interpolate(Color("eccb92"), clamp(p.y * 0.2, 0.0, 1.0)).lightened(tone + 0.02).darkened(steepness * 0.35)


func _build_scenery():
	var rng = RandomNumberGenerator.new()
	rng.seed = 14
	_build_pool()
	_build_plain()
	_build_bay()
	_build_skyline(rng)
	var farm = ModelLibrary.get_model("rumah_tani", SaudiModels.MUD)
	for i in FARMS.size():
		_place_solid(farm, Transform(Basis(Vector3.UP, [0.4, 2.4, 1.9][i]), Vector3(FARMS[i].x, height_at(FARMS[i].x, FARMS[i].z), FARMS[i].z)))

	# Palm gardens in rows round the pool, as they are planted for the water.
	var palms: Array = []
	for row in 9:
		for column in 8:
			var x = OASIS.x - 17.5 + column * 5.0 + rng.randf_range(-0.6, 0.6)
			var z = OASIS.y - 21.0 + row * 5.2 + rng.randf_range(-0.6, 0.6)
			if ((Vector2(x, z) - OASIS) / POOL).length() < 1.55 or ((Vector2(x, z) - OASIS) / Vector2(21, 25)).length() > 1.0 or _near_farm(x, z):
				continue
			_plant(palms, rng, x, z)
	_scatter(ModelLibrary.get_model("date_palm", ModelLibrary.LEAF).mesh, palms, true)

	var trees: Array = []
	while trees.size() < 26:
		_try_place(trees, rng, 5.0)
	_scatter(ModelLibrary.get_model("acacia", Color("7f9a52")).mesh, trees, true)
	var shrubs: Array = []
	while shrubs.size() < 130:
		_try_place(shrubs, rng, 4.0)
	_scatter(ModelLibrary.get_model("desert_shrub", Color("9aa560")).mesh, shrubs, false)
	var rocks: Array = []
	while rocks.size() < 50:
		_try_place(rocks, rng, 9.0)
	_scatter(ModelLibrary.get_model("sandstone", Color("c07a4c")).mesh, rocks, true)
	_close_edges()


func _near_farm(x: float, z: float):
	return U.any(FARMS, Cb.new(self, "_fn_saudi_terrain0", [x, z]))


func _try_place(into: Array, rng, max_height: float):
	var x = rng.randf_range(-126, 126)
	var z = rng.randf_range(-134, 78)
	if (abs(x) < 83.0 and z > -63.0 and z < 31.0) or _city_mask(x, z) > 0.0 or _valley_mask(x, z) > 0.0 or _near_farm(x, z) or _bay(x, z) > -5.0 or _road_mask(x, z) > 0.0 or _is_dock(x, z) \
			or ((Vector2(x, z) - OASIS) / Vector2(20, 24)).length() < 1.0 or height_at(x, z) > max_height:
		return
	if max(abs(height_at(x + 1.0, z) - height_at(x - 1.0, z)), abs(height_at(x, z + 1.0) - height_at(x, z - 1.0))) < 1.6:
		_plant(into, rng, x, z)


func _plant(into: Array, rng, x: float, z: float):
	var turned = Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.85, 1.3))
	into.append(Transform(turned, Vector3(x, height_at(x, z) - 0.1, z)))


func _place_solid(model, at: Transform):
	var node = MeshInstance.new()
	node.mesh = model.mesh
	node.transform = at
	add_child(node)
	for solid in model.solids:
		_block(solid.size, at * Transform(Basis.IDENTITY, solid.get_center()))


func _block(size: Vector3, at: Transform):
	var box = BoxShape.new()
	box.extents = (size) * 0.5
	var shape = CollisionShape.new()
	shape.shape = box
	shape.transform = at
	add_child(shape)


func _build_pool():
	var plane = PlaneMesh.new()
	plane.size = POOL * 2.9
	var material = ShaderMaterial.new()
	material.shader = preload("res://scripts/environment/water.shader")
	St.waters.append(material)
	material.set_shader_param("shallow", Color("4fb3a6"))
	var water = MeshInstance.new()
	water.mesh = plane
	water.material_override = material
	water.translation = Vector3(OASIS.x, WATER, OASIS.y)
	water.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	# Reeds along the edge.
	var kit = MeshKit.new()
	for i in 46:
		var a = TAU * i / 46.0 + sin(i * 2.3) * 0.05
		var foot = OASIS + Vector2(cos(a), sin(a)) * POOL * (1.12 + 0.05 * (i % 3))
		var at = Vector3(foot.x, height_at(foot.x, foot.y) - 0.1, foot.y)
		if i % 7 > 1:
			for blade in 3:
				kit.beam(at + Vector3(blade * 0.12, 0, 0), at + Vector3(blade * 0.16 - 0.05, 1.0 + 0.25 * ((i + blade) % 3), 0.1), 0.05, MeshKit.foliage(Color("7f9f4a")))
	var reeds = MeshInstance.new()
	reeds.mesh = kit.commit()
	reeds.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(reeds)


## Open desert as far as the eye reaches, seen over the last dunes.
func _build_plain():
	var kit = MeshKit.new()
	var FAR: float = 480.0
	var inner = half_size - Vector2(2, 2)
	for part in [[Vector2(0, -(FAR + inner.y) * 0.5), Vector2(FAR * 2.0, FAR - inner.y)], [Vector2((FAR + BAY.x) * 0.5, (FAR + inner.y) * 0.5), Vector2(FAR - BAY.x, FAR - inner.y)],
			[Vector2(-(FAR + inner.x) * 0.5, (BAY.y - MIDDLE - inner.y) * 0.5), Vector2(FAR - inner.x, inner.y + BAY.y - MIDDLE)], [Vector2((FAR + inner.x) * 0.5, 0), Vector2(FAR - inner.x, inner.y * 2.0)]]:
		var at: Vector2 = part[0] + Vector2(0, MIDDLE)
		var half: Vector2 = part[1] * 0.5
		var quad: Array = [Vector3(at.x - half.x, -0.45, at.y - half.y), Vector3(at.x + half.x, -0.45, at.y - half.y),
				Vector3(at.x + half.x, -0.45, at.y + half.y), Vector3(at.x - half.x, -0.45, at.y + half.y)]
		kit.face(quad, Vector3(at.x, -90, at.y), Color("e4bd80"))
	for i in 40:
		var a = TAU * i / 40.0 + sin(i * 5.1) * 0.06
		var reach = 190.0 + 90.0 * abs(sin(i * 1.7))
		if _bay(cos(a) * reach, sin(a) * reach) > -45.0:
			continue
		kit.blob(Vector3(cos(a) * reach, -6.0, sin(a) * reach), Vector3(38.0, 9.0 + 9.0 * abs(sin(i * 2.9)), 26.0), Color("e0b576") if i % 4 else Color("b9794e"), 0.12, i)
	# Bays and sandbanks along the coast in the distance.
	for i in 16:
		var reach = 16.0 + i * 24.0
		var wide = 12.0 + 9.0 * abs(sin(i * 2.3))
		kit.blob(Vector3(-inner.x - reach, -1.3, BAY.y + 2.0 * sin(i * 1.9)), Vector3(18.0, 1.0, wide), Color("e9cd95"), 0.1, i)
		kit.blob(Vector3(BAY.x + 2.0 * sin(i * 2.7), -1.3, inner.y + MIDDLE + reach), Vector3(wide, 1.0, 18.0), Color("e9cd95"), 0.1, i + 20)
	var node = MeshInstance.new()
	node.mesh = kit.commit()
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## The Red Sea, out to the horizon.
func _build_bay():
	var plane = PlaneMesh.new()
	plane.size = Vector2(384 + 12, 444 + 8)
	var material = Finish.new_sea()
	var water = MeshInstance.new()
	water.mesh = plane
	water.material_override = material
	water.translation = Vector3(BAY.x + 12.0 - plane.size.x * 0.5, WATER, BAY.y - 8.0 + plane.size.y * 0.5)
	water.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(water)


## Nobody walks off the map: the crest of the outer dunes is as far as it goes.
func _close_edges():
	_block(Vector3(2, 80, 268), Transform(Basis.IDENTITY, Vector3(131.0, 20, MIDDLE)))
	# In the west there is a gate, where the bridge to the empty land begins.
	var gate = SpareLand.BRIDGE_Z
	var wide = SpareLand.BRIDGE_HALF
	var north = MIDDLE - 134.0
	var south = MIDDLE + 134.0
	_block(Vector3(2, 80, gate - wide - north), Transform(Basis.IDENTITY, Vector3(-137.0, 20, (gate - wide + north) * 0.5)))
	_block(Vector3(2, 80, south - gate - wide), Transform(Basis.IDENTITY, Vector3(-137.0, 20, (south + gate + wide) * 0.5)))
	_block(Vector3(280, 80, 2), Transform(Basis.IDENTITY, Vector3(0, 20, 82.0)))
	_block(Vector3(280, 80, 2), Transform(Basis.IDENTITY, Vector3(0, 20, -138.0)))


## Ordinary offices and flats, none of them a landmark.
func _build_skyline(rng):
	var paints: Array = [Color("d8cbb0"), Color("b9c4c6"), Color("c9b894"), Color("e4dcc8"), Color("a8b5b8")]
	var kit = MeshKit.new()
	for row in 3:
		for column in 12:
			var at = Vector3(CITY.position.x + 4.5 + column * 8.1 + rng.randf_range(-0.8, 0.8), 0.0, CITY.position.y + 5.0 + row * 10.0 + rng.randf_range(-1.0, 1.0))
			at.y = height_at(at.x, at.z) - 0.3
			var half = Vector2(rng.randf_range(1.9, 2.9), rng.randf_range(1.9, 2.9))
			var tall = rng.randf_range(8.0, 15.0) + (2 - row) * 5.0
			SaudiModels.skyline_tower(kit, at, half, tall, paints[(row * 3 + column) % paints.size()], row * 12 + column)
			_block(Vector3(half.x * 2.0, tall, half.y * 2.0), Transform(Basis.IDENTITY, at + Vector3.UP * tall * 0.5))
	var node = MeshInstance.new()
	node.mesh = kit.commit()
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _fn_saudi_terrain0(farm, x, z):
	return Vector2(x - farm.x, z - farm.z).length() < 6.5
