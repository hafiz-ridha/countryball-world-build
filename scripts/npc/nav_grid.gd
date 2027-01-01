class_name NavGrid
extends Reference
## Walkable cells of the build area, derived from what the player has placed.

const CLEARANCE = 0.7
const GRASS_COST = 1.6
const ROAD_COST = 5.0
## Solids lower than this can be rolled over.
const STEP_HEIGHT = 0.15
## Solids that begin above this can be walked under.
const HEAD_ROOM = 1.5

var _astar = AStar2D.new()
var _width: int = 0
var _height: int = 0
## One byte per cell: 1 is solid.
var _solid = PoolByteArray()
var _region = Rect2()
## Cells on roads and rails: fine to cross, no place to linger.
var _road = {}
## Instance id of a placed object -> [cells it blocks, cells it paves, kind of
## paving]. A placed object never changes; an edit replaces it.
var _taken = {}
## Point id -> how many objects block it, pave it, or are road there.
var _solid_count = {}
var _paved_count = {}
var _road_count = {}
## Point id -> weight, where it is not grass.
var _weights = {}


func _init(area: Rect2):
	_region = Rect2(area.position.floor(), area.size.floor())
	_width = int(_region.size.x)
	_height = int(_region.size.y)
	_solid.resize(_width * _height)
	_solid.fill(0)
	_astar.reserve_space(_width * _height)
	for y in _height:
		for x in _width:
			_astar.add_point(y * _width + x, Vector2(x, y), GRASS_COST)
	for y in _height:
		for x in _width:
			var id = y * _width + x
			if x + 1 < _width:
				_astar.connect_points(id, id + 1)
			if y + 1 < _height:
				_astar.connect_points(id, id + _width)
				if x + 1 < _width:
					_astar.connect_points(id, id + _width + 1)
					_astar.connect_points(id + 1, id + _width)


func _id(cell: Vector2):
	return int(cell.y - _region.position.y) * _width + int(cell.x - _region.position.x)


## Diagonal steps need both neighbours to be open. `x` and `y` are the corner of
## a square of four cells.
func _join_square(x: int, y: int):
	if x < 0 or y < 0 or x + 1 >= _width or y + 1 >= _height:
		return
	var id = y * _width + x
	_join(id, id + _width + 1, _solid[id + 1] == 0 and _solid[id + _width] == 0)
	_join(id + 1, id + _width, _solid[id] == 0 and _solid[id + _width + 1] == 0)


func _join(a: int, b: int, on: bool):
	if on != _astar.are_points_connected(a, b):
		if on:
			_astar.connect_points(a, b)
		else:
			_astar.disconnect_points(a, b)


## Only looks at what came or went since the last time.
func rebuild(objects):
	var present = {}
	var touched = {}
	for object in objects.objects.values():
		var key = object.get_instance_id()
		present[key] = true
		if not _taken.has(key):
			_add(object, key, objects.catalog, touched)
	for key in _taken.keys():
		if not present.has(key):
			_remove(key, touched)
	for id in touched:
		var road = _road_count.get(id, 0) > 0
		var cell = Vector2(id % _width, id / _width) + _region.position
		if road:
			_road[cell] = true
		else:
			_road.erase(cell)
		var weight = 1.0 if _paved_count.get(id, 0) > 0 else ROAD_COST if road else GRASS_COST
		if weight != _weights.get(id, GRASS_COST):
			_weights[id] = weight
			_astar.set_point_weight_scale(id, weight)
	for id in touched:
		var solid = 1 if _solid_count.get(id, 0) > 0 else 0
		if solid != _solid[id]:
			_solid[id] = solid
			_astar.set_point_disabled(id, solid == 1)
			var x = id % _width
			var y = id / _width
			for corner in [[x - 1, y - 1], [x, y - 1], [x - 1, y], [x, y]]:
				_join_square(corner[0], corner[1])


func _add(object, key: int, catalog, touched: Dictionary):
	var item: Dictionary = catalog.items[object.state["item"]]
	var layer: String = item["layer"]
	var covers = []
	var kind = ""
	if layer == "road" or layer == "pavement":
		var half = catalog.footprint(item["id"]) * 0.5
		covers = _cells_near(object, AABB(Vector3(-half.x, 0, -half.y), Vector3(half.x, 0, half.y) * 2.0), 0.0)
		kind = "pavement" if layer == "pavement" else "crossing" if item.get("tile", "") == "crossing" else "road"
	var paves = []
	for cell in covers:
		var id = _id(cell)
		paves.append(id)
		touched[id] = true
		if kind != "road":
			_paved_count[id] = _paved_count.get(id, 0) + 1
		if kind != "pavement":
			_road_count[id] = _road_count.get(id, 0) + 1
	var blocks = {}
	for solid in catalog.model(item["id"], int(object.state["color"])).solids:
		if solid.end.y > STEP_HEIGHT and solid.position.y < HEAD_ROOM:
			for cell in _cells_near(object, solid, CLEARANCE):
				blocks[_id(cell)] = true
	# Ground that is closed although nothing solid stands there: x, z, width, depth.
	for area in item.get("closed", []):
		for cell in _cells_near(object, AABB(Vector3(area[0] - area[2] * 0.5, 0, area[1] - area[3] * 0.5), Vector3(area[2], 1, area[3])), 0.3):
			blocks[_id(cell)] = true
	for id in blocks:
		touched[id] = true
		_solid_count[id] = _solid_count.get(id, 0) + 1
	_taken[key] = [blocks.keys(), paves, kind]


func _remove(key: int, touched: Dictionary):
	var taken = _taken[key]
	_taken.erase(key)
	for id in taken[0]:
		touched[id] = true
		_solid_count[id] -= 1
	for id in taken[1]:
		touched[id] = true
		if taken[2] != "road":
			_paved_count[id] -= 1
		if taken[2] != "pavement":
			_road_count[id] -= 1


func is_free(point: Vector3):
	var cell = _cell(point)
	return _region.has_point(cell) and _solid[_id(cell)] == 0


## Whether this place lies within the land that residents know their way in.
func covers(point: Vector3):
	return _region.has_point(_cell(point))


func is_road(point: Vector3):
	return _road.has(_cell(point))


## Closest free cell centre within `radius` metres, or Vector3.INF.
func nearest_free(point: Vector3, radius: int = 6, off_road = false):
	var center = _clamped(_cell(point))
	if _solid[_id(center)] == 0 and not (off_road and _road.has(center)):
		return _center(center)
	var best = Vector3.INF
	var best_distance = INF
	for dy in range(-radius, radius + 1):
		for dx in range(-radius, radius + 1):
			var cell = center + Vector2(dx, dy)
			var distance = Vector2(dx, dy).length_squared()
			if distance < best_distance and _region.has_point(cell) and _solid[_id(cell)] == 0 \
					and not (off_road and _road.has(cell)):
				best_distance = distance
				best = _center(cell)
	return best


func _clamped(cell: Vector2):
	return Vector2(clamp(cell.x, _region.position.x, _region.end.x - 1), clamp(cell.y, _region.position.y, _region.end.y - 1))


## Empty when there is no complete route.
func path(from: Vector3, to: Vector3):
	var result: Array = []
	var start = nearest_free(from)
	var goal = nearest_free(to, 2)
	if U.fin(start) and U.fin(goal):
		for cell in _astar.get_point_path(_id(_cell(start)), _id(_cell(goal))):
			result.append(_center(cell + _region.position))
	return result


func _cell(point: Vector3):
	return Vector2(U.floori(point.x), U.floori(point.z))


func _center(cell: Vector2):
	return Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)


## Cells whose centre lies within `margin` of a box given in object space.
func _cells_near(object, box: AABB, margin: float):
	var result: Array = []
	var middle = object.transform.xform(box.get_center())
	var reach = Vector2(box.size.x, box.size.z).length() * 0.5 + margin
	var inverse = object.transform.affine_inverse()
	for z in range(U.floori(middle.z - reach), U.ceili(middle.z + reach) + 1):
		for x in range(U.floori(middle.x - reach), U.ceili(middle.x + reach) + 1):
			var cell = Vector2(x, z)
			if not _region.has_point(cell):
				continue
			var local = inverse.xform(_center(cell))
			var dx = max(max(box.position.x - local.x, local.x - box.end.x), 0.0)
			var dz = max(max(box.position.z - local.z, local.z - box.end.z), 0.0)
			if dx * dx + dz * dz <= margin * margin + 0.0001:
				result.append(cell)
	return result
