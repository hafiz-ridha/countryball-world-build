class_name Meadow
extends Spatial
## Grass and little flowers on free ground round the player. The land is cut
## into squares; each is one mesh, made when the player comes near and kept
## until something is built there. Desert countries get a few dry tufts.

const SIZE = 10.0
const FLOWERS = ["fff6e6", "ffd84f", "ff9fb8", "b79cf0", "ff8a5c"]
## Squares made in a frame at most.
const PACE = 1

## Metres; 0 leaves the meadow out.
var reach = 0.0 setget _set_reach

var _world
var _cells = {}
var _material
var _wanted = []
var _where = Vector2.INF
var _turn = 0
var _stale = {}


func setup(world):
	_world = world
	_material = ShaderMaterial.new()
	_material.shader = preload("res://scripts/environment/meadow.shader")
	St.finish__meadow = _material
	_set_reach(reach)


## From the settings: nothing, usual or wide.
func use_level(level: int):
	var usual = 20.0 if GameInput.is_console() else 30.0
	_set_reach([0.0, usual, usual * 1.45][level])


func _set_reach(value):
	reach = value
	if _material != null:
		_material.set_shader_param("reach", max(value, 1.0))
	_where = Vector2.INF
	if value <= 0.0:
		for key in _cells:
			_cells[key].queue_free()
		_cells = {}
		_wanted = []


## Something was built or taken away.
func touch():
	for key in _cells:
		_stale[key] = true
	_where = Vector2.INF


func _process(_delta):
	if reach <= 0.0 or _world == null or _world.player == null:
		return
	var at = _world.player.global_translation
	var other = _world.player2.global_translation if _world.get("player2") != null and is_instance_valid(_world.player2) else at
	_material.set_shader_param("walkers", Plane(at.x, at.z, other.x, other.z))
	var here = Vector2(at.x, at.z)
	if here.distance_to(_where) > 3.0:
		_where = here
		_look(here)
	for _i in PACE:
		if not _wanted.empty():
			_make(_wanted.pop_front())


func _look(here: Vector2):
	var wide = int(ceil(reach / SIZE))
	var middle = (here / SIZE).floor()
	var near = []
	for x in range(-wide, wide + 1):
		for z in range(-wide, wide + 1):
			var key = middle + Vector2(x, z)
			var away = ((key + Vector2(0.5, 0.5)) * SIZE).distance_to(here)
			if away < reach + SIZE * 0.5 and (not _cells.has(key) or _stale.has(key)):
				near.append([away, key])
	near.sort_custom(self, "_nearer")
	_wanted = []
	for entry in near:
		_wanted.append(entry[1])
	for key in _cells.keys():
		if ((key + Vector2(0.5, 0.5)) * SIZE).distance_to(here) > reach + SIZE * 1.8:
			_cells[key].queue_free()
			_cells.erase(key)
			_stale.erase(key)


func _nearer(a, b):
	return a[0] < b[0]


func _make(key: Vector2):
	if _cells.has(key):
		_cells[key].queue_free()
	_stale.erase(key)
	var node = MeshInstance.new()
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	node.mesh = _grow(key)
	node.material_override = _material
	node.translation = Vector3(key.x * SIZE, 0, key.y * SIZE)
	add_child(node)
	_cells[key] = node


func _grow(key: Vector2):
	var rng = RandomNumberGenerator.new()
	rng.seed = int(key.x * 7919.0 + key.y * 104729.0) + 77
	var corner = key * SIZE
	var middle = corner + Vector2(SIZE, SIZE) * 0.5
	var taken = []
	var square = Rect2(corner, Vector2(SIZE, SIZE))
	for uid in _world.objects.near(Vector3(middle.x, 0, middle.y), SIZE):
		if not _world.objects.objects.has(uid):
			continue
		var shape = _world.objects._corners(_world.objects.objects[uid].state)
		var bounds = Rect2(shape[0], Vector2.ZERO).expand(shape[1]).expand(shape[2]).expand(shape[3])
		if not bounds.grow(1.0).intersects(square):
			continue
		var grown = []
		var heart = (shape[0] + shape[2]) * 0.5
		for point in shape:
			grown.append(point + (point - heart).normalized() * 0.45)
		taken.append(PoolVector2Array(grown))
	var points = []
	var colors = []
	var marks = []
	var clump = Vector2(rng.randf(), rng.randf()) * SIZE
	for i in (28 if GameInput.is_console() else 46):
		# Half of them in a clump, for a natural look.
		var spot = Vector2(rng.randf(), rng.randf()) * SIZE
		if i % 2 == 0:
			spot = clump + Vector2(rng.randfn(0.0, 1.5), rng.randfn(0.0, 1.5))
		var kind = rng.randf()
		var turn = rng.randf() * TAU
		var place = corner + spot
		if spot.x < 0.0 or spot.y < 0.0 or spot.x > SIZE or spot.y > SIZE or _is_taken(place, taken):
			continue
		var height = _world.terrain.height_at(place.x, place.y)
		if height < -0.3 or height > 14.0:
			continue
		var ground = _world.terrain._color(Vector3(place.x, height, place.y), 0.0)
		var green = ground.h > 0.16 and ground.h < 0.45
		if not green and (kind > 0.16 or ground.s < 0.2):
			continue
		var root = Vector3(spot.x, height - 0.02, spot.y)
		var tall = rng.randf_range(0.2, 0.42)
		var tone = ground if green else Color("a89a4e")
		for blade in 5:
			var way = turn + blade * TAU / 5.0
			var out = Vector3(cos(way), 0, sin(way))
			var side = Vector3(-out.z, 0, out.x) * 0.05
			var size = tall * (0.7 + 0.3 * sin(blade * 2.3 + turn))
			var from = root + out * 0.05
			for entry in [[from - side, 1.0], [from + side, 1.0], [from + out * size * 0.45 + Vector3(0, size, 0), 0.0]]:
				points.append(entry[0])
				marks.append(Vector2(size, entry[1]))
				colors.append(tone.darkened(0.22) if entry[1] > 0.5 else tone.lightened(0.16))
		if green and kind < 0.3:
			_flower(points, colors, marks, root, tall + 0.08, Color(FLOWERS[int(abs(key.x * 3 + key.y * 5 + int(kind * 7.0))) % FLOWERS.size()]))
	if points.empty():
		return null
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PoolVector3Array(points)
	arrays[Mesh.ARRAY_COLOR] = PoolColorArray(colors)
	arrays[Mesh.ARRAY_TEX_UV] = PoolVector2Array(marks)
	var up = []
	for _p in points:
		up.append(Vector3.UP)
	arrays[Mesh.ARRAY_NORMAL] = PoolVector3Array(up)
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Four petals round a yellow heart, a little tilted.
func _flower(points, colors, marks, root: Vector3, tall: float, petal: Color):
	var heart = root + Vector3(0.03, tall, 0.02)
	var parts = [[root, root + Vector3(0.025, 0, 0), heart, Color("5d9a44")]]
	for i in 4:
		var way = i * TAU * 0.25 + root.x
		var out = Vector3(cos(way), 0.25, sin(way)) * 0.13
		var side = Vector3(-out.z, 0, out.x) * 0.55
		parts.append([heart, heart + out + side, heart + out - side, petal])
	parts.append([heart + Vector3(-0.045, 0.03, -0.03), heart + Vector3(0.045, 0.03, -0.03), heart + Vector3(0, 0.03, 0.05), Color("ffcf3a") if petal.s > 0.5 and petal.h < 0.1 or petal.v > 0.99 else Color("fff0a8")])
	for part in parts:
		for i in 3:
			points.append(part[i])
			colors.append(part[3])
			marks.append(Vector2(tall, 1.0 if part[i].y <= root.y else 0.0))


func _is_taken(place: Vector2, taken: Array):
	for shape in taken:
		if Geometry.is_point_in_polygon(place, shape):
			return true
	return false
