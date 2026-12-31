class_name U
extends Reference
## Small helpers for what GDScript 3.5 does not have.


## The text in the chosen language; Indonesian is the text itself.
static func t(text: String):
	return TranslationServer.translate(text)


static func maxi(a, b):
	return int(max(a, b))


static func mini(a, b):
	return int(min(a, b))


static func absi(a):
	return int(abs(a))


static func clampi(v, a, b):
	return int(clamp(v, a, b))


static func floori(v):
	return int(floor(v))


static func ceili(v):
	return int(ceil(v))


static func roundi(v):
	return int(round(v))


static func randi_range(a: int, b: int):
	return a + randi() % (b - a + 1)


static func finite(v):
	return abs(v) < 1.0e15


static func fin(v):
	return finite(v.x) and finite(v.y) and finite(v.z)


static func alpha(color: Color, a: float):
	return Color(color.r, color.g, color.b, a)


static func luminance(c: Color):
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


static func scale_basis(v: Vector3):
	return Basis(Vector3(v.x, 0, 0), Vector3(0, v.y, 0), Vector3(0, 0, v.z))


static func look_basis(direction: Vector3, up: Vector3 = Vector3.UP):
	return Transform.IDENTITY.looking_at(direction, up).basis


static func pick(list):
	return list[randi() % list.size()] if list.size() > 0 else null


static func copy(list):
	return list.duplicate()


## Like Array.slice in Godot 4: the end is not included.
static func slice(list, from: int, to: int = 0x7fffffff):
	var result = []
	for i in range(from, int(min(to, list.size()))):
		result.append(list[i])
	return result


static func filter(list, test):
	var result = []
	for entry in list:
		if test.run([entry]):
			result.append(entry)
	return result


static func map(list, change):
	var result = []
	for entry in list:
		result.append(change.run([entry]))
	return result


static func any(list, test):
	for entry in list:
		if test.run([entry]):
			return true
	return false


static func all(list, test):
	for entry in list:
		if not test.run([entry]):
			return false
	return true


static func find_custom(list, test):
	for i in list.size():
		if test.run([list[i]]):
			return i
	return -1


## The one font of the game, in any size.
static func font(size: int, outline: int = 0):
	size = int(round(size * St.text_scale))
	var key = size * 100 + outline
	if not St.fonts.has(key):
		var result = DynamicFont.new()
		result.font_data = preload("res://assets/fonts/OpenSans_SemiBold.ttf")
		result.add_fallback(preload("res://assets/fonts/buttons.ttf"))
		result.size = size
		result.outline_size = outline
		result.use_filter = true
		result.use_mipmaps = size > 25
		St.fonts[key] = result
	return St.fonts[key]


## All buttons below a node.
static func buttons(node):
	var result = []
	for child in node.get_children():
		if child is Button:
			result.append(child)
		result += buttons(child)
	return result


## One mesh out of many copies: the GLES2 renderer draws every instance of a
## MultiMesh by itself, which is slow on a handheld. `colors` may be empty.
static func merged(mesh: Mesh, transforms: Array, colors: Array = []):
	var from = mesh.surface_get_arrays(0)
	var vertices = PoolVector3Array()
	var normals = PoolVector3Array()
	var tints = PoolColorArray()
	var uvs = PoolVector2Array()
	var index = from[Mesh.ARRAY_INDEX]
	var order = PoolIntArray()
	var count = from[Mesh.ARRAY_VERTEX].size()
	for i in transforms.size():
		var at: Transform = transforms[i]
		vertices.append_array(at.xform(from[Mesh.ARRAY_VERTEX]))
		if from[Mesh.ARRAY_NORMAL] != null:
			normals.append_array(Transform(at.basis.orthonormalized(), Vector3.ZERO).xform(from[Mesh.ARRAY_NORMAL]))
		if not colors.empty():
			for _j in count:
				tints.append(colors[i])
		elif from[Mesh.ARRAY_COLOR] != null:
			tints.append_array(from[Mesh.ARRAY_COLOR])
		if from[Mesh.ARRAY_TEX_UV] != null:
			uvs.append_array(from[Mesh.ARRAY_TEX_UV])
		if index != null:
			for j in index:
				order.append(j + i * count)
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	if normals.size() > 0:
		arrays[Mesh.ARRAY_NORMAL] = normals
	if tints.size() > 0:
		arrays[Mesh.ARRAY_COLOR] = tints
	if uvs.size() > 0:
		arrays[Mesh.ARRAY_TEX_UV] = uvs
	if order.size() > 0:
		arrays[Mesh.ARRAY_INDEX] = order
	var result = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	result.surface_set_material(0, mesh.surface_get_material(0))
	return result


## Whether two values hold the same; dictionaries only compare by identity.
static func same(a, b):
	return JSON.print(a, "", true) == JSON.print(b, "", true)


## Files, for the tests.
static func remove(path: String):
	Directory.new().remove(path)


static func make_dir(path: String):
	Directory.new().make_dir_recursive(path)


static func read(path: String):
	var file = File.new()
	if file.open(path, File.READ) != OK:
		return ""
	return file.get_as_text()


static func files_at(path: String):
	var result = []
	var folder = Directory.new()
	if folder.open(path) == OK:
		folder.list_dir_begin(true, true)
		var file = folder.get_next()
		while file != "":
			if not folder.current_is_dir():
				result.append(file)
			file = folder.get_next()
	return result


static func snap(viewport):
	var picture = viewport.get_texture().get_data()
	picture.flip_y()
	return picture
