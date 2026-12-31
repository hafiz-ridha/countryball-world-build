class_name CountryTerrain
extends StaticBody
## Low-poly terrain. A country overrides height, colour and scenery.

const CELL = 2.0
const RIVER_WIDTH = 3.4
const PIER_TOP = 0.06

## Land for new districts, laid between the old village plain and the scenery
## round it: WIDER metres to the east and to the west, DEEPER to the north.
const WIDER = 40.0
const DEEPER = 56.0
## The land lies a little to the north of the middle of the world.
var MIDDLE = -12.0
const TILE = 24

var half_size = Vector2(140, 134)

## Points on the water surface of the river, from spring to sea.
var river = PoolVector3Array()

## The water of the river, or null.
var river_node

## The empty land off the coast, when it is there.
var spare = null

var _river_bounds = Rect2()
## Where the harbour lies: areas that stay under its planks.
var _docks = []
var _columns: int = 0
var _rows: int = 0
var _heights = PoolRealArray()


## The data file of the country, before build().
func prepare(config: Dictionary):
	_docks = Harbour.areas(config)


func build():
	St.waters.clear()
	St.finish__seas.clear()
	collision_layer = 1
	collision_mask = 0
	_columns = int(half_size.x * 2.0 / CELL) + 1
	_rows = int(half_size.y * 2.0 / CELL) + 1
	var key = _key()
	var kept = Baked.fetch(key)
	if kept != null:
		_heights = kept.get_meta("heights")
	else:
		_heights.resize(_columns * _rows)
		for r in _rows:
			for c in _columns:
				_heights[r * _columns + c] = _height(c * CELL - half_size.x, r * CELL - half_size.y + MIDDLE)
	_build_mesh(kept, key)
	Finish.set_land(_beach_sand(), _seabed(), Rect2(-half_size.x, MIDDLE - half_size.y, half_size.x * 2.0, half_size.y * 2.0))
	_build_scenery()


## Colour of the beaches.
func _beach_sand():
	return Color("ecd9a4")


## A small picture of the land from above, half grey at the level of the sea and
## darker below: the water reads its depth from it.
func _seabed():
	var data = PoolByteArray()
	data.resize(_columns * _rows)
	for i in _columns * _rows:
		data[i] = int(clamp(0.5 + (_heights[i] + 0.7) / 6.0, 0.0, 1.0) * 255.0)
	var image = Image.new()
	image.create_from_data(_columns, _rows, false, Image.FORMAT_L8, data)
	var texture = ImageTexture.new()
	texture.create_from_image(image, Texture.FLAG_FILTER)
	return texture


## Name under which the finished ground is kept.
func _key():
	return "terrain " + get_script().resource_path


## Height of the visible surface, matching its triangles.
func height_at(x: float, z: float):
	if spare != null and x < -112.0:
		var there = spare.height_at(x, z)
		if there > -90.0 and (x < -half_size.x or there > _ground_at(x, z)):
			return there
	return _ground_at(x, z)


## All that can be walked, driven and flown over, seen from above.
func whole():
	var all = Rect2(-half_size.x, MIDDLE - half_size.y, half_size.x * 2.0, half_size.y * 2.0)
	return all if spare == null else all.merge(spare.AREA.grow(6.0))


func _ground_at(x: float, z: float):
	var gx = clamp((x + half_size.x) / CELL, 0.0, _columns - 1.001)
	var gz = clamp((z - MIDDLE + half_size.y) / CELL, 0.0, _rows - 1.001)
	var c = int(gx)
	var r = int(gz)
	var fx = gx - c
	var fz = gz - r
	var h00 = _heights[r * _columns + c]
	var h10 = _heights[r * _columns + c + 1]
	var h01 = _heights[(r + 1) * _columns + c]
	var h11 = _heights[(r + 1) * _columns + c + 1]
	if fx + fz <= 1.0:
		return h00 + (h10 - h00) * fx + (h01 - h00) * fz
	return h11 + (h01 - h11) * (1.0 - fx) + (h10 - h11) * (1.0 - fz)


## Points along running water, for its sound.
func water_points():
	return river


## The landscape is described as if the plain were small; these two convert.
static func small(x: float, z: float):
	var nx = clamp(x, -40.0, 40.0) if abs(x) < 40.0 + WIDER else x - sign(x) * WIDER
	return Vector2(nx, z if z > -28.0 else -28.0 if z > -28.0 - DEEPER else z + DEEPER)


static func wide(x: float, z: float):
	return Vector2(x + sign(x) * WIDER if abs(x) > 40.0 else x, z - DEEPER if z < -28.0 else z)


static func wide_rect(area: Rect2):
	var from = wide(area.position.x, area.position.y)
	return Rect2(from, wide(area.end.x, area.end.y) - from)


func _height(x: float, z: float):
	return _dredge(x, z, _carve(x, z, _land(x, z)))


## Nothing sticks out of the quay, and the ship has water under its keel.
func _dredge(x: float, z: float, land: float):
	for dock in _docks:
		var area: Rect2 = dock[0]
		var off = max(abs(x - area.position.x - area.size.x * 0.5) - area.size.x * 0.5, abs(z - area.position.y - area.size.y * 0.5) - area.size.y * 0.5)
		land = lerp(land, min(land, dock[1]), smoothstep(3.0, 0.5, off))
	return land


func _is_dock(x: float, z: float):
	for dock in _docks:
		if dock[0].grow(3.0).has_point(Vector2(x, z)):
			return true
	return false


## Shape of the land before the river cuts through it.
func _land(_x: float, _z: float):
	return 0.0


func _color(_center: Vector3, _steepness: float):
	return Color.green


func _build_scenery():
	pass


func _build_mesh(kept, key: String):
	var whole = kept
	if whole == null:
		whole = _surface(0, 0, _columns, _rows)
		if St.baking:
			whole.set_meta("heights", _heights)
			whole.set_meta("shape", whole.create_trimesh_shape())
			Baked.keep(key, whole)
	# In pieces, so that what lies behind the camera is not drawn.
	for r in range(0, _rows - 1, TILE):
		for c in range(0, _columns - 1, TILE):
			var name_now = "%s %d %d" % [key, c, r]
			var mesh = Baked.fetch(name_now)
			if mesh == null:
				mesh = _surface(c, r, U.mini(c + TILE + 1, _columns), U.mini(r + TILE + 1, _rows))
				Baked.keep(name_now, mesh)
			mesh.surface_set_material(0, Finish.ground())
			var instance = MeshInstance.new()
			instance.mesh = mesh
			instance.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
			add_child(instance)
	var shape = CollisionShape.new()
	shape.shape = whole.get_meta("shape") if whole.has_meta("shape") else whole.create_trimesh_shape()
	add_child(shape)


func _surface(from_c: int, from_r: int, to_c: int, to_r: int):
	var vertices = []
	var normals = []
	var colors = []
	for r in range(from_r, to_r - 1):
		for c in range(from_c, to_c - 1):
			var a = _point(c, r)
			var b = _point(c + 1, r)
			var d = _point(c, r + 1)
			var e = _point(c + 1, r + 1)
			for tri in [[a, b, d], [b, e, d]]:
				var p: Vector3 = tri[0]
				var q: Vector3 = tri[1]
				var s: Vector3 = tri[2]
				var normal = (s - p).cross(q - p).normalized()
				var color = _color((p + q + s) / 3.0, 1.0 - normal.y)
				for v in [p, q, s]:
					vertices.append(v)
					normals.append(normal)
					colors.append(color)
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PoolVector3Array(vertices)
	arrays[Mesh.ARRAY_NORMAL] = PoolVector3Array(normals)
	arrays[Mesh.ARRAY_COLOR] = PoolColorArray(colors)
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _point(c: int, r: int):
	return Vector3(c * CELL - half_size.x, _heights[r * _columns + c], r * CELL - half_size.y + MIDDLE)


## Non-interactive repeated scenery, one draw call per kind.
func _scatter(mesh, transforms: Array, shadows: bool):
	# Copies become a few meshes, by place, so that those out of view are skipped.
	var cells = {}
	for at in transforms:
		var cell = Vector2(floor(at.origin.x / 50.0), floor(at.origin.z / 50.0))
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(at)
	for cell in cells:
		var node = MeshInstance.new()
		node.mesh = U.merged(mesh, cells[cell])
		if not shadows:
			node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(node)


## Lays a river through these points, from spring to sea.
func _plan_river(course: Array):
	var curve = Curve3D.new()
	curve.bake_interval = 1.5
	course = course.duplicate()
	for i in course.size():
		course[i] = wide(course[i].x, course[i].y)
	for i in course.size():
		var before = course[U.maxi(i - 1, 0)]
		var after = course[U.mini(i + 1, course.size() - 1)]
		var bend = (after - before) * 0.17
		curve.add_point(Vector3(course[i].x, 0, course[i].y), Vector3(-bend.x, 0, -bend.y), Vector3(bend.x, 0, bend.y))
	var level = INF
	for point in curve.get_baked_points():
		# Water never climbs, and it ends at sea level.
		level = max(min(level, _land(point.x, point.z) - 0.15), -0.72)
		river.append(Vector3(point.x, level, point.z))
		_river_bounds = _river_bounds.expand(Vector2(point.x, point.z)) if river.size() > 1 else Rect2(point.x, point.z, 0, 0)


## Distance to the river and the height of its surface there.
func _river_near(x: float, z: float):
	var best = INF
	var level: float = 0.0
	if _river_bounds.grow(8.0).has_point(Vector2(x, z)):
		for point in river:
			var d = (point.x - x) * (point.x - x) + (point.z - z) * (point.z - z)
			if d < best:
				best = d
				level = point.y
	return Vector2(sqrt(best), level)


func _carve(x: float, z: float, land: float):
	var near = _river_near(x, z)
	if near.x > 6.0:
		return land
	var bank = lerp(max(land, near.y + 0.2) if z < 40.0 else land, land, smoothstep(3.6, 6.0, near.x))
	return lerp(min(near.y - 0.6, land), bank, smoothstep(1.4, 3.4, near.x))


func _build_river():
	var tool_now = SurfaceTool.new()
	tool_now.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var along: float = 0.0
	for i in river.size():
		var ahead = river[U.mini(i + 1, river.size() - 1)] - river[U.maxi(i - 1, 0)]
		var side = Vector3(-ahead.z, 0, ahead.x).normalized() * RIVER_WIDTH * 0.5
		if i > 0:
			along += river[i].distance_to(river[i - 1])
		for across in [-1.0, 1.0]:
			tool_now.add_normal(Vector3.UP)
			tool_now.add_uv(Vector2(across * 0.5 + 0.5, along * 0.5))
			tool_now.add_vertex(river[i] + side * across)
	var material = ShaderMaterial.new()
	material.shader = preload("res://scripts/environment/flow.shader")
	St.waters.append(material)
	var node = MeshInstance.new()
	node.mesh = tool_now.commit()
	node.material_override = material
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	river_node = node


## Wooden pier running south; the ferry calls at its far end.
func _build_pier(area: Rect2):
	var kit = MeshKit.new()
	var wood = Color("9a7146")
	var middle = area.get_center()
	var planks = int(area.size.y / 0.7)
	for i in planks:
		kit.box(Vector3(middle.x, PIER_TOP - 0.12, area.position.y + (i + 0.5) * 0.7), Vector3(area.size.x, 0.12, 0.62),
				wood if i % 2 else wood.lightened(0.07))
	for i in 7:
		for side in [-1.0, 1.0]:
			var at = Vector3(middle.x + side * 1.5, -4.0, area.position.y + 1.5 + i * 3.6)
			kit.cylinder(at, 0.13, 0.13, 4.0 + PIER_TOP + (0.75 if i % 2 == 0 else 0.0), 6, wood.darkened(0.35))
	kit.box(Vector3(middle.x - 1.5, PIER_TOP + 0.75, area.end.y - 1.4), Vector3(0.3, 0.3, 0.3), MeshKit.lamp(Color("ffe9a8")))
	var node = MeshInstance.new()
	node.mesh = kit.commit()
	add_child(node)
	var box = BoxShape.new()
	box.extents = (Vector3(area.size.x, 0.12, area.size.y)) * 0.5
	var shape = CollisionShape.new()
	shape.shape = box
	shape.translation = Vector3(middle.x, PIER_TOP - 0.06, middle.y)
	add_child(shape)
