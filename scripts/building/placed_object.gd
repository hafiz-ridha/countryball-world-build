class_name PlacedObject
extends Spatial
## One object the player can edit. `state` is exactly what the save file stores.

const PICK_LAYER = 8

var uid: int = 0
var state = {}
## The state as the save file writes it, made when it is first needed.
var text = ""

## Draws this object while its square of land is not joined; see ObjectChunks.
var model
var chunk
## Never joined with others.
var always_alone = false
var is_small = false
var is_flat = false
## Fills its whole cell, so that nothing behind it can be seen.
var is_whole_block = false

var _inside = false
var _water
var _variant = ""
var _hide_inside: Array = []
## Radius of its footprint.
var reach: float = 0.0


func setup(object_uid: int, new_state: Dictionary, catalog):
	uid = object_uid
	state = new_state
	var look = catalog.model(state["item"], int(state["color"]))
	model = MeshInstance.new()
	model.mesh = look.mesh
	add_child(model)
	if state["item"] == "fountain":
		_water = FountainWater.new()
		add_child(_water)

	if not look.solids.empty():
		var body = StaticBody.new()
		body.collision_layer = 2
		body.collision_mask = 0
		for solid in look.solids:
			add_box(body, solid)
		add_child(body)

	# Slopes of a bridge: middle, size and pitch in degrees.
	for ramp in catalog.items[state["item"]].get("ramps", []):
		var slope = StaticBody.new()
		slope.collision_layer = 2
		slope.collision_mask = 0
		add_box(slope, AABB(Vector3(-ramp[3], -ramp[4], -ramp[5]) * 0.5, Vector3(ramp[3], ramp[4], ramp[5])))
		slope.translation = Vector3(ramp[0], ramp[1], ramp[2])
		slope.rotation_degrees.x = ramp[6]
		add_child(slope)

	var is_landmark = catalog.items[state["item"]]["category"] == "landmark"
	var pick = Area.new()
	pick.collision_layer = PICK_LAYER
	pick.collision_mask = 0
	pick.monitoring = false
	if look.solids.empty() or not is_landmark:
		add_box(pick, look.mesh.get_aabb())
	else:
		# Towers over an open square: only what is really there can be clicked,
		# and only inside it does the camera hide it.
		var bounds = look.mesh.get_aabb()
		add_box(pick, AABB(bounds.position, Vector3(bounds.size.x, 0.3, bounds.size.z)))
		for solid in look.solids:
			add_box(pick, solid)
		_hide_inside = look.solids
	add_child(pick)

	always_alone = is_landmark
	is_small = look.mesh.get_aabb().end.y < ObjectChunks.SMALL and catalog.items[state["item"]]["layer"] == "prop"
	is_flat = look.mesh.get_aabb().end.y < 0.5 and catalog.items[state["item"]]["layer"] in ["road", "pavement"]
	is_whole_block = catalog.is_stack(state["item"]) and state["item"] != "block_glass" and look.solids.size() == 1 and \
			min(look.solids[0].size.x, min(look.solids[0].size.y, look.solids[0].size.z)) > 0.99
	if is_flat:
		model.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	reach = catalog.footprint(state["item"]).length() * 0.5
	translation = JsonData.to_vec3(state["position"])
	rotation_degrees.y = state["rotation"]


## Road tiles take the shape their neighbours call for, whatever their rotation.
func set_variant(variant: String, catalog):
	if variant == _variant:
		return
	_variant = variant
	model.mesh = catalog.model(state["item"], int(state["color"]), variant).mesh
	model.rotation_degrees.y = -float(state["rotation"])
	if chunk != null:
		get_parent().chunks.touch(self)


## Hides the model, but not its shadow, while the camera is inside it.
func update_for_camera(camera_position: Vector3):
	var at = model.global_transform.affine_inverse().xform(camera_position)
	var inside = model.get_aabb().grow(0.3).has_point(at)
	if inside and not _hide_inside.empty():
		inside = U.any(_hide_inside, Cb.new(self, "_fn_placed_object0", [at]))
	if inside == _inside:
		return
	_inside = inside
	get_parent().chunks.set_apart(self, inside)
	if not is_flat:
		model.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_SHADOWS_ONLY if inside \
				else GeometryInstance.SHADOW_CASTING_SETTING_ON
	if _water != null:
		_water.visible = not inside


func is_inside():
	return _inside


## Whether a ray meets the shape itself, not only the box round it.
func is_hit(from: Vector3, along: Vector3):
	var back = model.global_transform.affine_inverse()
	var a = back.xform(from)
	var b = back.xform(from + along * 300.0)
	if model.mesh.get_surface_count() == 0:
		return true
	var arrays = model.mesh.surface_get_arrays(0)
	var points = arrays[Mesh.ARRAY_VERTEX]
	var order = arrays[Mesh.ARRAY_INDEX]
	if order == null or order.empty():
		return true
	var way = (b - a).normalized()
	for i in range(0, order.size(), 3):
		if Geometry.ray_intersects_triangle(a, way, points[order[i]], points[order[i + 1]], points[order[i + 2]]) != null:
			return true
	return false


static func add_box(parent, bounds: AABB):
	var box = BoxShape.new()
	box.extents = (bounds.size) * 0.5
	var shape = CollisionShape.new()
	shape.shape = box
	shape.translation = bounds.get_center()
	parent.add_child(shape)


func _fn_placed_object0(solid, at):
	return solid.grow(0.3).has_point(at)
