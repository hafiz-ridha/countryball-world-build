class_name WorldTerrain
extends CountryTerrain
## The landscape of a country as its data file describes it, in real metres.
## The town plain in the middle is always flat; everything round it comes from
## config["terrain"]: colours, mountains, a river, a far city, trees and homes.

## Never touched by a hill: x from -83 to 83, z from -87 to 30.
const PLAIN = Rect2(-83, -87, 166, 117)

## The world hands over its data file before it calls build().
var spec = {}
var config_name = ""

var _noise = OpenSimplexNoise.new()
var _tones = {}
var _pier = Rect2()


func _key():
	return "terrain " + config_name


func prepare(config: Dictionary):
	.prepare(config)
	spec = config["terrain"]
	config_name = config["world_id"]
	_noise.seed = int(spec["seed"])
	_noise.period = 1.0 / 0.055
	_noise.octaves = 5
	var deep = float(spec.get("deep", 0))
	half_size = Vector2(140, 134 + deep * 0.5)
	MIDDLE = -12.0 - deep * 0.5
	for name in spec["colors"]:
		_tones[name] = Color(spec["colors"][name])
	if spec.has("river"):
		var course = []
		for point in spec["river"]:
			course.append(Vector2(point[0], point[1]))
		_plan_course(course)
	if spec.has("pier"):
		_pier = Rect2(spec["pier"][0], spec["pier"][1], spec["pier"][2], spec["pier"][3])


func _outside(x: float, z: float):
	return max(max(PLAIN.position.x - x, x - PLAIN.end.x), max(PLAIN.position.y - z, z - PLAIN.end.y))


func _land(x: float, z: float):
	var bumps = _noise.get_noise_2d(x, z)
	var out = _outside(x, z)
	if out <= 0.0:
		return 0.0
	var h = max(bumps + 0.25, 0.0) * float(spec.get("rolling", 2.0)) * smoothstep(0.0, 14.0, out)
	# The shore in the south, and the edge of the world.
	var shore = smoothstep(30.0, 56.0, z)
	h -= shore * 3.2
	var edge = min(min(x + half_size.x, half_size.x - x), min(z - MIDDLE + half_size.y, half_size.y - z + MIDDLE))
	h = lerp(-5.0, h, smoothstep(2.0, 17.0, edge + bumps * 4.0))
	if abs(x) < 90.0:
		# Open water for the boats, without shoals.
		h = min(h, lerp(4.0, -2.4, smoothstep(40.0, 52.0, z) * smoothstep(90.0, 82.0, abs(x))))
	for hill in spec.get("hills", []):
		h = max(h, _hill(hill, x, z, bumps, out))
	for bed in spec.get("flats", []):
		# x, z, half width, half depth, height, how far the slope beside it reaches.
		var off = max(abs(x - bed[0]) - bed[2], abs(z - bed[1]) - bed[3])
		h = lerp(h, bed[4], smoothstep(bed[5], 0.0, off))
	if spec.has("ramp"):
		h = _ramp(h, x, z)
	return h * smoothstep(0.0, 3.0, out)


func _hill(hill: Dictionary, x: float, z: float, bumps: float, out: float):
	var dx = x - hill["x"]
	var dz = z - hill["z"]
	var tall = float(hill["h"])
	var d = Vector2(dx / hill["r"], dz / hill.get("rz", hill["r"])).length()
	var y = -9.0
	if d < 1.25:
		match hill["kind"]:
			"cone":
				# Gentle at the foot and steep near a cut-off top.
				y = tall * pow(max(1.0 - d, 0.0), 1.45) * 1.0
				y = min(y, tall * 0.9 + bumps * 0.8) + bumps * 1.2 * smoothstep(0.0, 0.5, 1.0 - d)
			"dome":
				y = tall * smoothstep(1.0, 0.0, d) * (1.0 + bumps * 0.45)
			"mesa":
				var rim = d + bumps * 0.07
				y = tall * smoothstep(1.0, 0.76, rim) * (0.93 + 0.07 * smoothstep(0.76, 0.2, rim)) + bumps * 0.9
				y = max(y, tall * 0.42 * smoothstep(1.24, 0.9, rim))
			"karst":
				y = tall * smoothstep(1.0, 0.6, d + bumps * 0.12) * (0.82 + 0.18 * (1.0 - d)) + bumps * 2.0
			"peak":
				# A pyramid with four faces and a bent top.
				var lean = float(hill.get("lean", 0.0)) * pow(max(1.0 - d, 0.0), 2.0)
				var a = (abs(dx + lean) + abs(dz)) / hill["r"]
				var b = max(abs(dx + lean), abs(dz)) * 1.18 / hill["r"]
				var e = max(a * 0.8, b)
				y = tall * pow(max(1.0 - e, 0.0), 1.18) + bumps * 2.4 * smoothstep(0.0, 0.3, 1.0 - e)
			"ridge":
				y = tall * smoothstep(1.0, 0.1, d) * (0.8 + abs(bumps) * 1.1)
			"dune":
				var wave = d + sin(dx * 0.11 + dz * 0.07) * 0.08
				y = tall * smoothstep(1.0, 0.0, wave) + max(sin(dx * 0.19 - dz * 0.13), 0.0) * 0.9 * smoothstep(1.0, 0.6, wave)
	return y * smoothstep(0.0, 6.0, out) if y > 0.0 else y


## A straight way with an even slope: {"x", "half", "from", "to", "low", "high"}.
func _ramp(h: float, x: float, z: float):
	var way = spec["ramp"]
	var along = clamp(inverse_lerp(way["from"], way["to"], z), 0.0, 1.0)
	var level = lerp(way["low"], way["high"], along)
	var past = max(min(way["from"], way["to"]) - z, z - max(way["from"], way["to"]))
	var off = max(abs(x - way["x"]) - way["half"], past)
	return lerp(h, level, smoothstep(9.0, 0.0, off))


func _tone(name: String, or_name: String = "grass"):
	return _tones.get(name, _tones[or_name])


func _beach_sand():
	return _tone("sand")


func _color(at: Vector3, steepness: float):
	var tone = _noise.get_noise_2d(at.x * 3.0, at.z * 3.0) * 0.05
	if _river_near(at.x, at.z).x < 2.6:
		return _tone("bank", "sand").lightened(tone + 0.02)
	for bed in spec.get("flats", []):
		if bed.size() > 6 and abs(at.x - bed[0]) < bed[2] + 1.0 and abs(at.z - bed[1]) < bed[3] + 1.0:
			return Color(bed[6]).lightened(tone + 0.02)
	if at.y < -0.35:
		return _tone("sand").lightened(tone + 0.05)
	if spec.has("snow") and at.y > float(spec["snow"]) + _noise.get_noise_2d(at.x * 4.0, at.z * 4.0) * 5.0 and steepness < float(spec.get("snow_hold", 0.55)):
		return Color("f7f9fb").darkened(max(tone, 0.0) + steepness * 0.12)
	if at.y > 3.0:
		if steepness > float(spec.get("bare", 0.3)):
			return _tone("rock").lightened(tone + 0.03)
		return _tone("high").lightened(tone + 0.03)
	return _tone("grass").lightened(tone + 0.05)


func _build_scenery():
	var rng = RandomNumberGenerator.new()
	rng.seed = int(spec["seed"]) + 3
	if not river.empty():
		_build_river()
	if _pier.size.x > 0.0:
		_build_pier(_pier)
	if spec.has("city"):
		_build_city(rng, spec["city"])
	for home in spec.get("homes", []):
		var model = ModelLibrary.get_model(home[0], Color(home[1]))
		_place_solid(model, Transform(Basis(Vector3.UP, deg2rad(home[4])), Vector3(home[2], height_at(home[2], home[3]) - 0.05, home[3])))
	for wood in spec.get("woods", []):
		# model, colour, x, z, width, depth, how many, lowest, highest, size
		var places = []
		for i in int(wood[6]) * 8:
			if places.size() >= int(wood[6]):
				break
			_try(places, rng, Rect2(wood[2], wood[3], wood[4], wood[5]), wood[7], wood[8], wood[9] if wood.size() > 9 else 1.0)
		if not places.empty():
			_scatter(ModelLibrary.get_model(wood[0], Color(wood[1])).mesh, places, true)


func _is_kept(x: float, z: float):
	if _outside(x, z) < 1.5 or _river_near(x, z).x < 4.5 or _pier.grow(2.0).has_point(Vector2(x, z)) or _is_dock(x, z):
		return true
	for bed in spec.get("flats", []):
		if max(abs(x - bed[0]) - bed[2], abs(z - bed[1]) - bed[3]) < 2.0:
			return true
	if spec.has("ramp") and abs(x - spec["ramp"]["x"]) < spec["ramp"]["half"] + 2.0:
		return true
	for home in spec.get("homes", []):
		if Vector2(x - home[2], z - home[3]).length() < 8.0:
			return true
	if spec.has("city"):
		var c = spec["city"]
		return Rect2(c["x"], c["z"], c["w"], c["d"]).grow(2.0).has_point(Vector2(x, z))
	return false


func _try(into: Array, rng, area: Rect2, low: float, high: float, scale: float):
	var x = area.position.x + rng.randf() * area.size.x
	var z = area.position.y + rng.randf() * area.size.y
	var y = height_at(x, z)
	var slope = max(abs(height_at(x + 1.0, z) - height_at(x - 1.0, z)), abs(height_at(x, z + 1.0) - height_at(x, z - 1.0)))
	if y < low or y > high or slope > 2.0 or _is_kept(x, z):
		return
	into.append(Transform(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.3) * scale), Vector3(x, y - 0.1, z)))


func _place_solid(model, at: Transform):
	var node = MeshInstance.new()
	node.mesh = model.mesh
	node.transform = at
	add_child(node)
	for solid in model.solids:
		var box = BoxShape.new()
		box.extents = solid.size * 0.5
		var shape = CollisionShape.new()
		shape.shape = box
		shape.transform = at * Transform(Basis.IDENTITY, solid.get_center())
		add_child(shape)


## The far city, in the manner of the country. It stands on a flat of its own.
func _build_city(rng, city: Dictionary):
	var paints = []
	for paint in city["paints"]:
		paints.append(Color(paint))
	var roofs = []
	for paint in city.get("roofs", ["#8f5a45"]):
		roofs.append(Color(paint))
	var key = _key() + " city"
	var mesh = Baked.fetch(key)
	var kit = MeshKit.new()
	var room = Vector2(city["w"] / float(city["columns"]), city["d"] / float(city["rows"]))
	var boxes = []
	for row in int(city["rows"]):
		for column in int(city["columns"]):
			var at = Vector3(city["x"] + (column + 0.5) * room.x + rng.randf_range(-0.6, 0.6), 0, city["z"] + (row + 0.5) * room.y + rng.randf_range(-0.8, 0.8))
			at.y = height_at(at.x, at.z) - 0.3
			var back = 1.0 - row / float(U.maxi(int(city["rows"]) - 1, 1))
			var tall = rng.randf_range(city["low"], city["high"]) * (0.75 + back * 0.5)
			var half = Vector2(rng.randf_range(0.32, 0.42) * room.x, rng.randf_range(0.3, 0.4) * room.y)
			var paint = paints[(row * 3 + column) % paints.size()]
			if mesh == null:
				_city_house(kit, city["style"], at, half, tall, paint, roofs[(row + column * 2) % roofs.size()], row * 13 + column)
			boxes.append([at, half, tall])
	if mesh == null:
		mesh = kit.commit()
		Baked.keep(key, mesh)
	mesh.surface_set_material(0, MeshKit.shared_material())
	for box_at in boxes:
		var box = BoxShape.new()
		box.extents = Vector3(box_at[1].x, box_at[2] * 0.5, box_at[1].y)
		var shape = CollisionShape.new()
		shape.shape = box
		shape.translation = box_at[0] + Vector3.UP * box_at[2] * 0.5
		add_child(shape)
	var node = MeshInstance.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _city_house(k, style: String, at: Vector3, half: Vector2, tall: float, paint: Color, roof: Color, number: int):
	var kit = TownKit
	var size = Vector3(half.x * 2.0, tall, half.y * 2.0)
	if style == "towers":
		MalaysiaModels.tower(k, at, half, tall, paint, number)
		return
	k.box(at, size, paint)
	var lit = MeshKit.window(Color("5f7f8f"))
	var floors = U.maxi(int(tall / 3.0), 1)
	for f in floors:
		for side in [0, 1, 3]:
			var length = size.x if side == 0 else size.z
			if number % 3 == 0 or style == "slabs":
				kit.quad(k, side, at, half, 0, f * tall / floors + 1.0, length - 0.8, 1.2, lit if (f + number) % 3 else Color("5f7f8f"))
			else:
				var n = U.maxi(int(length / 2.2), 1)
				for i in n:
					kit.quad(k, side, at, half, (i - (n - 1) * 0.5) * length / n, f * tall / floors + 0.8, 0.8, 1.5, lit if (f * 2 + i + number) % 3 else Color("5f7f8f"))
	var up = at + Vector3.UP * tall
	match style:
		"mansard": kit.top(k, "mansard", up, size.x + 0.3, size.z + 0.3, 2.2, roof, paint)
		"gables": kit.top(k, "front" if number % 2 else "gable", up, size.x + 0.4, size.z + 0.4, min(size.x, size.z) * 0.55, roof, paint)
		"hips": kit.top(k, "hip", up, size.x + 0.6, size.z + 0.6, min(size.x, size.z) * 0.3, roof, paint)
		"pagodas": kit.top(k, "temple", up, size.x + 1.4, size.z + 1.4, 2.4, roof, paint)
		"flats":
			kit.top(k, "rim", up, size.x, size.z, 0.6, paint.darkened(0.08), paint)
			if number % 2:
				k.box(up + Vector3(size.x * 0.2, 0, 0), Vector3(size.x * 0.4, 1.8, size.z * 0.5), paint.lightened(0.08))
			if number % 4 == 0:
				kit.dome(k, up + Vector3(-size.x * 0.2, 0.3, 0), 1.0, roof)
		_: kit.top(k, "deck", up, size.x, size.z, 0.4, roof, paint)


## Like _plan_river, but the points are already real.
func _plan_course(course: Array):
	var curve = Curve3D.new()
	curve.bake_interval = 1.5
	for i in course.size():
		var bend = (course[U.mini(i + 1, course.size() - 1)] - course[U.maxi(i - 1, 0)]) * 0.17
		curve.add_point(Vector3(course[i].x, 0, course[i].y), Vector3(-bend.x, 0, -bend.y), Vector3(bend.x, 0, bend.y))
	var level = 99.0
	for point in curve.get_baked_points():
		level = max(min(level, _land(point.x, point.z) - 0.15), -0.72)
		river.append(Vector3(point.x, level, point.z))
		_river_bounds = _river_bounds.expand(Vector2(point.x, point.z)) if river.size() > 1 else Rect2(point.x, point.z, 0, 0)
