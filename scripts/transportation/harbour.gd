class_name Harbour
extends StaticBody
## The port of a country, the same in every world whatever has been built: a
## quay with a terminal where the cruise ship lies, and a jetty on the beach for
## the small boats. config["harbour"] is {"at": [x, z], "yaw", "outer": the side
## on which the ship lies, "jetty": [x, z]}; +Z of the port looks out to sea.

## As high as the old pier; see CountryTerrain.PIER_TOP.
const TOP = 0.06
const LENGTH = 38.0
const HALF = 5.0
const JETTY = 18.0
const SHIP_AT = 25.0

var ship
var _data = {}


static func has(config: Dictionary):
	return config.has("harbour")


static func frame(data: Dictionary, key = "at"):
	return Transform(Basis(Vector3.UP, deg2rad(data.get("yaw", 0))), Vector3(data[key][0], 0, data[key][1]))


## Ground that has to stay low and free of trees: [area in the world, height].
static func areas(config: Dictionary):
	var result = []
	if has(config):
		var data = config["harbour"]
		var o = float(data["outer"])
		var place = frame(data)
		result.append([_area(place, Vector3(-o * 17.5, 0, 3.0), Vector3(o * HALF, 0, 14.0)), -0.25])
		result.append([_area(place, Vector3(-HALF, 0, 3.0), Vector3(HALF, 0, LENGTH)), -0.25])
		result.append([_area(place, Vector3(o * (HALF + 1.5), 0, SHIP_AT - 8.0), Vector3(o * 13.0, 0, LENGTH + 20.0)), -2.8])
		result.append([_area(frame(data, "jetty"), Vector3(-1.2, 0, 3.0), Vector3(1.2, 0, JETTY + 2.0)), -0.25])
	return result


static func _area(place: Transform, low: Vector3, high: Vector3):
	var a = place.xform(low)
	var b = place.xform(high)
	return Rect2(min(a.x, b.x), min(a.z, b.z), abs(a.x - b.x), abs(a.z - b.z))


func setup(config: Dictionary):
	_data = config["harbour"]
	collision_layer = 1
	collision_mask = 0
	var o = float(_data["outer"])
	var place = frame(_data)
	var top = TOP
	var stone = Color("c9c2b4")
	var key = "harbour " + config["world_id"]
	var mesh = Baked.fetch(key)
	var kit = MeshKit.new()
	if mesh == null:
		kit.box(Vector3(0, -4.6, LENGTH * 0.5 + 0.75), Vector3(HALF * 2.0, 4.6 + top, LENGTH - 1.5), stone)
		kit.box(Vector3(-o * 11.2, -4.6, 7.5), Vector3(12.6, 4.6 + top, 12.0), stone.darkened(0.04))
		# A paler edge, a painted lane and joints between the slabs.
		for side in [-1.0, 1.0]:
			kit.box(Vector3(side * (HALF - 0.25), top, LENGTH * 0.5 + 6.9), Vector3(0.5, 0.05, LENGTH - 13.8), Color("e9e2d2"))
		kit.box(Vector3(0, top, LENGTH - 0.3), Vector3(HALF * 2.0, 0.05, 0.5), Color("e9e2d2"))
		for i in 8:
			kit.box(Vector3(0, top, 4.0 + i * 4.2), Vector3(HALF * 2.0 - 1.0, 0.015, 0.08), stone.darkened(0.16))
		for i in 6:
			kit.box(Vector3(-o * 1.2, top, 5.0 + i * 5.2), Vector3(0.16, 0.02, 2.4), Color("f3d36a"))
		for i in 5:
			var z = 14.5 + i * 5.4
			kit.cylinder(Vector3(o * (HALF - 0.5), top, z), 0.17, 0.2, 0.42, 8, Color("3a4047"))
			kit.cylinder(Vector3(o * (HALF - 0.5), top + 0.42, z), 0.28, 0.28, 0.1, 8, Color("3a4047"))
			kit.box(Vector3(o * (HALF + 0.1), -0.9, z + 1.6), Vector3(0.24, 0.85, 0.7), Color("2a2c32"))
		for i in 4:
			var at = Vector3(-o * (HALF - 0.5), top, 8.0 + i * 9.0)
			kit.cylinder(at, 0.07, 0.1, 3.4, 6, Color("4a5560"))
			kit.box(at + Vector3(o * 0.45, 3.35, 0), Vector3(0.9, 0.08, 0.08), Color("4a5560"))
			kit.box(at + Vector3(o * 0.8, 3.12, 0), Vector3(0.36, 0.22, 0.26), MeshKit.lamp(Color("ffe9a8")))
		# Goods that wait for a ship.
		var paints = [Color("d8584a"), Color("3f7fbf"), Color("e8b23a"), Color("4c9a62"), Color("e98a3a")]
		for i in 5:
			var at = Vector3(-o * (HALF - 1.7 - (i % 2) * 0.1), top + (1.3 if i == 4 else 0.0), 20.0 + (i % 4) * 3.4 + (1.7 if i == 4 else 0.0))
			kit.box(at, Vector3(1.4, 1.3, 3.0), paints[i])
			for rib in 5:
				kit.box(at + Vector3(o * 0.71, 0.1, -1.2 + rib * 0.6), Vector3(0.05, 1.1, 0.12), paints[i].darkened(0.14))
		# The gate of the port, with an anchor over the way.
		for side in [-1.0, 1.0]:
			kit.box(Vector3(side * 3.4, top, 3.0), Vector3(0.45, 4.0, 0.45), Color("f4efe2"))
		kit.box(Vector3(0, top + 4.0, 3.0), Vector3(7.8, 0.7, 0.55), Color("2f6fae"))
		for face in [-1.0, 1.0]:
			kit.box(Vector3(0, top + 4.75, 3.0 + face * 0.02), Vector3(0.18, 1.3, 0.12), Color("ffc94d"))
			kit.box(Vector3(0, top + 5.6, 3.0 + face * 0.02), Vector3(0.8, 0.16, 0.12), Color("ffc94d"))
			kit.box(Vector3(0, top + 4.72, 3.0 + face * 0.02), Vector3(1.3, 0.18, 0.12), Color("ffc94d"))
		# Steps up to the deck of the ship.
		for i in 6:
			kit.box(Vector3(o * (HALF - 1.4 + i * 0.42), top, SHIP_AT), Vector3(0.44, 0.32 * (i + 1), 1.5), Color("f4efe2") if i % 2 else Color("dfe6e8"))
		_jetty(kit, place.affine_inverse() * frame(_data, "jetty"))
		mesh = kit.commit()
		Baked.keep(key, mesh)
	mesh.surface_set_material(0, MeshKit.shared_material())
	transform = place
	var node = MeshInstance.new()
	node.mesh = mesh
	add_child(node)
	_solid(Vector3(0, -2.3 + top * 0.5, LENGTH * 0.5 + 0.75), Vector3(HALF * 2.0, 4.6 + top, LENGTH - 1.5))
	_solid(Vector3(-o * 11.2, -2.3 + top * 0.5, 7.5), Vector3(12.6, 4.6 + top, 12.0))
	_solid(Vector3(-o * (HALF - 1.7), top + 0.65, 25.1), Vector3(1.4, 1.3, 13.4))
	for side in [-1.0, 1.0]:
		_solid(Vector3(side * 3.4, top + 2.0, 3.0), Vector3(0.45, 4.0, 0.45))
	var walk = place.affine_inverse() * frame(_data, "jetty")
	_solid(walk.xform(Vector3(0, top - 0.06, JETTY * 0.5 + 1.5)), Vector3(2.4, 0.12, JETTY) if _is_straight(walk) else Vector3(JETTY, 0.12, 2.4))
	var house = ModelLibrary.get_model(config["harbour"].get("terminal", "ferry_terminal"), Color(config["harbour"].get("color", "#3f6f8c")))
	var at = Transform(Basis(Vector3.UP, PI), Vector3(-o * 11.2, top, 7.6))
	var office = MeshInstance.new()
	office.mesh = house.mesh
	office.transform = at
	add_child(office)
	for solid in house.solids:
		_solid(at.xform(solid.get_center()), solid.size)
	ship = Spatial.new()
	VehicleLibrary.dress(ship, {"model": "cruise_ship", "color": config["harbour"].get("ship", "#2f6fae"), "riders": []}, load(config["flag"]))
	add_child(ship)
	ship.transform = berth(config["water_level"])


## Where the ship lies, bow to the sea, in the frame of the port.
func berth(water: float):
	return Transform(Basis(Vector3.UP, PI), Vector3(float(_data["outer"]) * (HALF + 3.9), water, SHIP_AT + 2.6))


## Places in the world where a traveller waits.
func gangway():
	return global_transform.xform(Vector3(float(_data["outer"]) * (HALF - 2.4), TOP, SHIP_AT))


func door():
	return global_transform.xform(Vector3(-float(_data["outer"]) * 11.2, TOP, 1.9))


func jetty_end():
	return frame(_data, "jetty").xform(Vector3(0, TOP, JETTY + 0.4))


static func _is_straight(walk: Transform):
	return abs(walk.basis.z.z) > 0.5


func _solid(at: Vector3, size: Vector3):
	var box = BoxShape.new()
	box.extents = size * 0.5
	var shape = CollisionShape.new()
	shape.shape = box
	shape.translation = at
	add_child(shape)


func _jetty(kit, at: Transform):
	var wood = Color("b98a55")
	var top = TOP
	var turned = not _is_straight(at)
	for i in int(JETTY / 0.7):
		var size = Vector3(2.4, 0.12, 0.62)
		kit.box(at.xform(Vector3(0, top - 0.12, 1.5 + (i + 0.5) * 0.7)), Vector3(size.z, size.y, size.x) if turned else size, wood if i % 2 else wood.lightened(0.08))
	for i in 5:
		for side in [-1.0, 1.0]:
			kit.cylinder(at.xform(Vector3(side * 1.15, -4.0, 3.0 + i * 4.0)), 0.1, 0.1, 4.0 + top + (0.7 if i % 2 == 0 else 0.0), 6, wood.darkened(0.35))
	kit.box(at.xform(Vector3(1.15, top + 0.7, 19.0)), Vector3(0.26, 0.26, 0.26), MeshKit.lamp(Color("ffe9a8")))
	# A life ring on the last post.
	for i in 10:
		var a = TAU * i / 10.0
		kit.box(at.xform(Vector3(-1.15 + cos(a) * 0.3, top + 0.42 + sin(a) * 0.3, 18.85)), Vector3(0.16, 0.16, 0.1), Color("e8674f") if i % 5 < 3 else Color("fff8ea"))
