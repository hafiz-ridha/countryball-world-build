class_name ObjectChunks
extends Spatial
## Draws everything that is placed with few draw calls: the objects of one
## square of land become one mesh. Every object keeps its own model, hidden, so
## that an edit only has to show them again; the square is joined anew once the
## player has been still for a moment.

const SIZE = 20.0
## Seconds without a change before a square is joined again.
const REST = 1.2
## Models lower than this are small things, not drawn from afar.
const SMALL = 3.2

## How far small things are drawn; a setting for the quality of the picture.
var small_range = 48.0 if GameInput.is_console() else 75.0

var _chunks = {}
var _since: float = 0.0
var _turn: int = 0


class Chunk:
	var objects = {}
	var big
	var small
	## Roads, paving and rails: they cast no shadow.
	var flat
	## Objects that must be drawn by themselves for now.
	var apart = {}
	var stale = true
	var joined = false
	var middle = Vector3.ZERO


func add(object):
	var key = _key(object)
	if not _chunks.has(key):
		var chunk = Chunk.new()
		chunk.big = _instance()
		chunk.small = _instance()
		chunk.flat = _instance()
		chunk.flat.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		if GameInput.is_console():
			chunk.small.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		chunk.middle = Vector3((key.x + 0.5) * SIZE, 0, (key.y + 0.5) * SIZE)
		_chunks[key] = chunk
	object.chunk = _chunks[key]
	object.chunk.objects[object.get_instance_id()] = object
	touch(object)


func remove(object):
	if object.chunk != null:
		touch(object)
		object.chunk.objects.erase(object.get_instance_id())
		object.chunk.apart.erase(object.get_instance_id())
		object.chunk = null


## The object looks different now.
func touch(object):
	_since = 0.0
	object.chunk.stale = true
	_open(object.chunk)


## Draws an object by itself for as long as `on`, so that it can be hidden.
func set_apart(object, on: bool):
	if object.chunk == null:
		return
	if on:
		object.chunk.apart[object.get_instance_id()] = true
		_open(object.chunk)
	else:
		object.chunk.apart.erase(object.get_instance_id())


## Joins everything at once, while the loading screen is up.
func flush():
	for chunk in _chunks.values():
		if chunk.stale:
			_join(chunk)
		if chunk.apart.empty():
			_close(chunk)


func _process(delta: float):
	_since += delta
	var all = _chunks.values()
	if all.empty():
		return
	var camera = get_viewport().get_camera()
	if camera != null:
		var eye = camera.global_transform.origin
		for i in range(Engine.get_idle_frames() % 8, all.size(), 8):
			var away = Vector2(all[i].middle.x - eye.x, all[i].middle.z - eye.z).length()
			all[i].small.visible = all[i].joined and away < small_range + eye.y
	if _since < REST:
		return
	# One at a time: joining takes a moment on a handheld.
	for _i in all.size():
		_turn = (_turn + 1) % all.size()
		var chunk = all[_turn]
		if chunk.apart.empty() and not chunk.joined:
			if chunk.stale:
				_join(chunk)
				_close(chunk)
				return
			_close(chunk)


func _key(object):
	return Vector2(floor(object.translation.x / SIZE), floor(object.translation.z / SIZE))


func _instance():
	var node = MeshInstance.new()
	node.visible = false
	add_child(node)
	return node


func _open(chunk):
	if chunk.joined:
		chunk.joined = false
		chunk.big.visible = false
		chunk.small.visible = false
		chunk.flat.visible = false
		for object in chunk.objects.values():
			object.model.visible = true


func _close(chunk):
	chunk.joined = true
	chunk.big.visible = true
	chunk.small.visible = true
	chunk.flat.visible = true
	for object in chunk.objects.values():
		if not object.always_alone:
			object.model.visible = false


func _join(chunk):
	var big = []
	var small = []
	var flat = []
	for object in chunk.objects.values():
		if not object.always_alone:
			(flat if object.is_flat else small if object.is_small else big).append(object)
	chunk.big.mesh = _joined(big)
	chunk.small.mesh = _joined(small)
	chunk.flat.mesh = _joined(flat)
	chunk.stale = false


static func _joined(objects: Array):
	if objects.empty():
		return null
	var vertices = PoolVector3Array()
	var normals = PoolVector3Array()
	var colors = PoolColorArray()
	var order = PoolIntArray()
	for object in objects:
		var first = vertices.size()
		var parts = _arrays(object.model.mesh)
		var at: Transform = object.transform * object.model.transform
		vertices.append_array(at.xform(parts[0]))
		normals.append_array(Transform(at.basis, Vector3.ZERO).xform(parts[1]))
		colors.append_array(parts[2])
		for i in parts[3]:
			order.append(first + i)
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = order
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, MeshKit.shared_material())
	return mesh


## Reading a mesh back is slow, so it is done once for every model.
static func _arrays(mesh):
	if not St.object_chunks__arrays.has(mesh):
		var from = mesh.surface_get_arrays(0)
		St.object_chunks__arrays[mesh] = [from[Mesh.ARRAY_VERTEX], from[Mesh.ARRAY_NORMAL], from[Mesh.ARRAY_COLOR], from[Mesh.ARRAY_INDEX]]
	return St.object_chunks__arrays[mesh]
