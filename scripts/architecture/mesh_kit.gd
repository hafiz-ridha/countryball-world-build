class_name MeshKit
extends Reference
## Builds flat-shaded low-poly models that all share one vertex-colour material,
## so every placed object costs a single draw call.


## Applied to every vertex; set it to place a sub-part, then reset it.
var xf = Transform.IDENTITY
## Collision boxes in model space.
var solids: Array = []

var _vertices = []
var _normals = []
var _colors = []
var _order = []


static func shared_material():
	if St.mesh_kit__material == null:
		St.mesh_kit__material = ShaderMaterial.new()
		St.mesh_kit__material.shader = preload("res://scripts/environment/world.shader")
	return St.mesh_kit__material


## Marks a colour as a lamp that glows at night. See world.shader.
static func lamp(color: Color):
	return U.alpha(color, 0.0)


## Marks a colour as a window that is lit from behind at night.
static func window(color: Color):
	return U.alpha(color, 0.25)


## Marks a colour as foliage that sways in the wind.
static func foliage(color: Color):
	return U.alpha(color, 0.5)


## Marks a colour as a wall that floodlights bring out at night.
static func floodlit(color: Color):
	return U.alpha(color, 0.75)


func commit():
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PoolVector3Array(_vertices)
	arrays[Mesh.ARRAY_NORMAL] = PoolVector3Array(_normals)
	arrays[Mesh.ARRAY_COLOR] = PoolColorArray(_colors)
	arrays[Mesh.ARRAY_INDEX] = PoolIntArray(_order)
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, shared_material())
	return mesh


## Convex polygon; it is wound to face away from `inside`.
func face(points: Array, inside: Vector3, color: Color):
	var middle = Vector3.ZERO
	for p in points:
		middle += p
	middle /= points.size()
	var normal = Vector3.ZERO
	for i in range(1, points.size() - 1):
		normal += (points[i] - points[0]).cross(points[i + 1] - points[0])
	if normal.length_squared() < 1e-10:
		return
	normal = normal.normalized()
	var flip = normal.dot(middle - inside) < 0.0
	if flip:
		normal = -normal
	normal = xf.basis.xform(normal).normalized()
	var first = _vertices.size()
	for p in points:
		_vertices.append(xf.xform(p))
		_normals.append(normal)
		_colors.append(color)
	for i in range(1, points.size() - 1):
		# Godot front faces are clockwise.
		_order.append(first)
		_order.append(first + (i if flip else i + 1))
		_order.append(first + (i + 1 if flip else i))


## Box standing on `base` (centre of its bottom face).
func box(base: Vector3, size: Vector3, color: Color, solid = false):
	frustum(base, Vector2(size.x, size.z), Vector2(size.x, size.z), size.y, color, true, true)
	if solid:
		solids.append(xf.xform(AABB(base - Vector3(size.x, 0.0, size.z) * 0.5, size)))


## Rectangular frustum: walls, hip roofs (a ridge is a top with zero depth).
func frustum(base: Vector3, bottom: Vector2, top: Vector2, height: float, color: Color, cap_top = false, cap_bottom = false):
	var b = _rect(base, bottom)
	var t = _rect(base + Vector3.UP * height, top)
	var inside = base + Vector3.UP * height * 0.5
	for i in 4:
		var j = (i + 1) % 4
		face([b[i], b[j], t[j], t[i]], inside, color)
	if cap_top:
		face(t, inside, color)
	if cap_bottom and not _on_ground(base):
		face(b, inside, color)


## Hip-roof tier with alternating tile courses and an underside.
func roof_tier(base: Vector3, bottom: Vector2, top: Vector2, height: float, color: Color, courses: int):
	for i in courses:
		var a = float(i) / courses
		var b = float(i + 1) / courses
		var lower = bottom.linear_interpolate(top, a)
		var shade = color if i % 2 == 0 else color.darkened(0.1)
		frustum(base + Vector3.UP * height * a, lower, bottom.linear_interpolate(top, b),
				height * (b - a), shade)
	face(_rect(base, bottom), base + Vector3.UP, color.darkened(0.45))
	var cap = color.darkened(0.25)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			beam(base + Vector3(bottom.x * sx, 0.0, bottom.y * sz) * 0.5,
					base + Vector3(top.x * sx * 0.5, height, top.y * sz * 0.5), 0.1, cap)


func beam(from: Vector3, to: Vector3, thickness: float, color: Color):
	var axis = (to - from).normalized()
	var helper = Vector3.RIGHT if abs(axis.y) > 0.9 else Vector3.UP
	var u = axis.cross(helper).normalized() * thickness * 0.5
	var v = axis.cross(u).normalized() * thickness * 0.5
	var ring: Array = [u + v, u - v, -u - v, v - u]
	var inside = (from + to) * 0.5
	for i in 4:
		var j = (i + 1) % 4
		face([from + ring[i], from + ring[j], to + ring[j], to + ring[i]], inside, color)
	face([from + ring[0], from + ring[1], from + ring[2], from + ring[3]], inside, color)
	face([to + ring[0], to + ring[1], to + ring[2], to + ring[3]], inside, color)


func cylinder(base: Vector3, radius: float, top_radius: float, height: float, sides: int, color: Color):
	var inside = base + Vector3.UP * height * 0.5
	var lower: Array = []
	var upper: Array = []
	for i in sides:
		var a = TAU * i / sides
		var dir = Vector3(cos(a), 0.0, sin(a))
		lower.append(base + dir * radius)
		upper.append(base + dir * top_radius + Vector3.UP * height)
	for i in sides:
		var j = (i + 1) % sides
		face([lower[i], lower[j], upper[j], upper[i]], inside, color)
	face(upper, inside, color)
	if not _on_ground(base):
		face(lower, inside, color)


## Nobody sees the underside of what stands on the ground.
func _on_ground(base: Vector3):
	return abs(base.y) < 0.001 and abs(xf.origin.y) < 0.001 and xf.basis.y.normalized().y > 0.999


## Low-poly ellipsoid; `wobble` makes foliage and rocks irregular.
func blob(center: Vector3, radii: Vector3, color: Color, wobble: float = 0.0, seed_value: int = 1):
	# Petals and the like need fewer faces.
	var tiny = max(radii.x, max(radii.y, radii.z)) < 0.17
	var SIDES: int = 5 if tiny else 7
	var RINGS: int = 3 if tiny else 4
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_value
	var rows: Array = []
	for r in RINGS + 1:
		var phi = PI * r / RINGS
		var row: Array = []
		for s in SIDES:
			var theta = TAU * (s + 0.5 * (r % 2)) / SIDES
			var k = 1.0 + rng.randf_range(-wobble, wobble)
			if r == 0 or r == RINGS:
				k = 1.0
			row.append(center + Vector3(sin(phi) * cos(theta), cos(phi), sin(phi) * sin(theta)) * radii * k)
		rows.append(row)
	for r in RINGS:
		for s in SIDES:
			var n = (s + 1) % SIDES
			var a: Vector3 = rows[r][s]
			var b: Vector3 = rows[r][n]
			var c: Vector3 = rows[r + 1][n]
			var d: Vector3 = rows[r + 1][s]
			var shade = color.lightened(0.08) if r < 2 else color.darkened(0.08)
			face([a, b, c], center, shade)
			face([a, c, d], center, shade)


func _rect(center: Vector3, size: Vector2):
	var x = size.x * 0.5
	var z = size.y * 0.5
	return [center + Vector3(-x, 0, -z), center + Vector3(x, 0, -z),
			center + Vector3(x, 0, z), center + Vector3(-x, 0, z)]
