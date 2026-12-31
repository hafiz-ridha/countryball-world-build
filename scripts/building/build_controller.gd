class_name BuildController
extends Spatial
## Build Mode: picks an item or an existing object, previews it and commits edits.

signal changed
signal message(text, is_error)
signal wants_filter
signal wants_favourite

enum Tool { SELECT, PLACE, MOVE, AREA }

var world
var camera_rig
var active = false
var tool_now = Tool.SELECT
var item_id = ""
var selected_uid: int = 0
var snap_enabled = true
## Why the preview cannot be placed right now; empty when it can.
var problem = ""

## Dragging lays tiles; true while the button that placed the first is held.
var district = District.new()
var _painting = false
var _paint_height = 0.0
var _rotation: float = 0.0
var _color: int = 0
var _ghost
var _ghost_model
var _ghost_base
var _ghost_state = {}
var _marker
var _grid
var _ok_material = _overlay(Color(0.35, 1.0, 0.5, 0.4))
var _bad_material = _overlay(Color(1.0, 0.25, 0.2, 0.5))


func _ready():
	_ghost = Spatial.new()
	_ghost_model = MeshInstance.new()
	_ghost_model.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_ghost_base = MeshInstance.new()
	_ghost_base.mesh = PlaneMesh.new()
	_ghost_base.translation.y = 0.14
	_ghost.add_child(_ghost_model)
	_ghost.add_child(_ghost_base)
	_ghost.visible = false
	add_child(_ghost)

	_marker = MeshInstance.new()
	_marker.mesh = PlaneMesh.new()
	_marker.material_override = _overlay(Color(1.0, 0.85, 0.2, 0.55))
	_marker.visible = false
	add_child(_marker)
	add_child(district)
	district.setup(world, _ok_material, _bad_material, _overlay(Color(0.3, 0.65, 1.0, 0.35)))
	world.connect("changed", self, "_on_world_changed")


func set_active(on: bool):
	active = on
	cancel()
	_select(0)
	if on and _grid == null:
		_build_grid()
	_refresh_grid()
	emit_signal("changed")


func choose_item(id: String):
	if world.is_landmark(id) and not world.landmarks.can_place():
		emit_signal("message", world.landmarks.problem_with({"item": id}, 0), false)
		return
	if tool_now == Tool.MOVE:
		world.lift(selected_uid, false)
	district.stop()
	_select(0)
	tool_now = Tool.PLACE
	if id != item_id:
		_color = 0
		_rotation = 0.0
	item_id = id
	_refresh_ghost()
	emit_signal("changed")


## Marks an area to work on many objects at once, or leaves that.
func toggle_area():
	if tool_now == Tool.AREA:
		cancel()
		return
	_leave_tool()
	_select(0)
	tool_now = Tool.AREA
	district.start()
	emit_signal("changed")


func paste_area():
	_leave_tool()
	_select(0)
	if district.paste():
		tool_now = Tool.AREA
	else:
		emit_signal("message", "Belum ada yang disalin", false)
	emit_signal("changed")


func cancel():
	district.stop()
	tool_now = Tool.SELECT
	item_id = ""
	problem = ""
	_ghost.visible = false
	emit_signal("changed")


func rotate_step(direction: int = 1):
	if tool_now == Tool.AREA:
		district.turn()
		emit_signal("changed")
		return
	if tool_now == Tool.SELECT:
		_edit_selected(Cb.new(self, "_fn_build_controller0", [direction]))
	else:
		_rotation = wrapf(_rotation + _step_for(item_id) * direction, 0.0, 360.0)


func next_color():
	if tool_now == Tool.AREA:
		# The same button gives a marked area its name.
		if district.step == District.Step.CHOSEN:
			var name_now = get_parent().zones.step(district.area)
			get_parent()._dirty = true
			emit_signal("message", U.t("Kawasan ini sekarang: %s") % U.t(name_now) if name_now != "" else "Kawasan ini tanpa nama lagi", false)
		return
	if has_landmark() or world.is_landmark(item_id):
		return
	if tool_now == Tool.SELECT:
		_edit_selected(Cb.new(self, "_fn_build_controller1", []))
	else:
		_color = (_color + 1) % world.catalog.color_count(item_id)
		_refresh_ghost()


func use_color(index: int):
	if tool_now == Tool.PLACE:
		_color = posmod(index, world.catalog.color_count(item_id))
		_refresh_ghost()


func start_move():
	if tool_now == Tool.AREA:
		district.take(false)
		emit_signal("changed")
		return
	if tool_now != Tool.SELECT or selected_uid == 0:
		return
	_take_from_selected()
	tool_now = Tool.MOVE
	world.lift(selected_uid, true)
	_marker.visible = false
	_refresh_ghost()
	emit_signal("changed")


## Something is selected; otherwise the button changes the category.
func can_duplicate():
	if tool_now == Tool.AREA:
		return district.step == District.Step.CHOSEN
	return tool_now == Tool.SELECT and selected_uid != 0


func duplicate_selected():
	if tool_now == Tool.AREA:
		district.take(true)
		emit_signal("changed")
		return
	if tool_now != Tool.SELECT or selected_uid == 0:
		return
	if has_landmark():
		emit_signal("message", "Landmark nasional hanya ada satu", true)
		return
	_take_from_selected()
	_select(0)
	tool_now = Tool.PLACE
	_refresh_ghost()
	emit_signal("changed")


func delete_selected():
	if tool_now == Tool.AREA:
		var count = district.remove()
		if count > 0:
			emit_signal("message", U.t("%d benda dihapus. Bisa diurungkan.") % count, false)
		emit_signal("changed")
		return
	if has_landmark():
		emit_signal("message", "Landmark nasional adalah bagian tetap dari dunia ini", true)
		return
	if tool_now == Tool.SELECT and selected_uid != 0:
		world.edit(selected_uid, {})


## True while the national landmark is selected.
func has_landmark():
	return selected_uid != 0 and selected_uid == world.landmarks.uid


func toggle_snap():
	snap_enabled = not snap_enabled
	_refresh_grid()
	emit_signal("changed")


func undo():
	_leave_tool()
	if not world.undo():
		emit_signal("message", "Tidak ada yang bisa dibatalkan", false)


func redo():
	_leave_tool()
	if not world.redo():
		emit_signal("message", "Tidak ada yang bisa diulangi", false)


func confirm():
	if tool_now == Tool.AREA:
		if district.step == District.Step.CHOSEN:
			district.take(false)
		else:
			var said = district.press(_ground_point())
			if said != "":
				emit_signal("message", said, true)
		emit_signal("changed")
		return
	if tool_now == Tool.SELECT:
		_select(_pick())
		emit_signal("changed")
		return
	_update_ghost()
	if not _ghost.visible:
		return
	if problem != "":
		emit_signal("message", problem, true)
		return
	if tool_now == Tool.MOVE:
		var uid = selected_uid
		cancel()
		world.edit(uid, _ghost_state)
	else:
		var uid = world.edit(0, _ghost_state)
		if world.is_landmark(item_id):
			# There is no second one to place.
			cancel()
			_select(uid)
			emit_signal("message", U.t("%s kini berdiri di %s!") % [U.t(world.landmarks.definition["name"]), U.t(world.landmarks.definition["country_name"])], false)
			emit_signal("changed")


func selected_state():
	return (world.objects[selected_uid]).state if world.objects.has(selected_uid) else {}


func _unhandled_input(event):
	if not active or event.is_echo():
		return
	if event is InputEventMouseButton:
		var button = event
		if button.button_index == BUTTON_LEFT and button.pressed and get_parent().hud.touch_covers(button.position):
			return
		if button.button_index == BUTTON_LEFT and button.pressed:
			var paints = tool_now == Tool.PLACE and world.catalog.items[item_id].get("paint", false)
			confirm()
			_paint_height = _ghost_state["position"][1] if not _ghost_state.empty() else 0.0
			_painting = paints and tool_now == Tool.PLACE
		return
	if event.is_action_pressed("build_confirm"):
		if tool_now == Tool.SELECT and selected_uid != 0 and _pick() == selected_uid:
			start_move()
		else:
			confirm()
	elif event.is_action_pressed("build_cancel"):
		escape()
	elif event.is_action_pressed("build_rotate") and tool_now == Tool.SELECT and selected_uid == 0:
		# With nothing in hand the button looks through the list instead.
		emit_signal("wants_filter")
	elif event.is_action_pressed("build_color") and tool_now == Tool.SELECT and selected_uid == 0 and GameInput.using_gamepad:
		paste_area()
	elif event.is_action_pressed("build_delete") and tool_now == Tool.PLACE:
		emit_signal("wants_favourite")
	elif event.is_action_pressed("build_delete") and tool_now == Tool.SELECT and selected_uid == 0:
		toggle_area()
	elif event.is_action_pressed("build_rotate"):
		rotate_step(-1 if event is InputEventKey and (event).shift else 1)
	elif event.is_action_pressed("build_move"):
		start_move()
	elif event.is_action_pressed("build_duplicate") and can_duplicate():
		# The same button also changes the category.
		GameInput.hold_off(["build_prev_category"])
		duplicate_selected()
	elif event.is_action_pressed("build_delete"):
		delete_selected()
	elif event.is_action_pressed("build_color"):
		next_color()
	elif event.is_action_pressed("build_grid"):
		toggle_snap()


## Steps back once: tool, then selection. False when there was nothing to leave.
func escape():
	if tool_now == Tool.AREA:
		if not district.back():
			cancel()
		emit_signal("changed")
		return true
	if tool_now != Tool.SELECT:
		_leave_tool()
		return true
	if selected_uid != 0:
		_select(0)
		emit_signal("changed")
		return true
	return false


func _process(_delta: float):
	if not active:
		return
	# Polled, because an analog trigger sends many events per press.
	if Input.is_action_just_pressed("build_undo"):
		undo()
	elif Input.is_action_just_pressed("build_redo"):
		redo()
	if tool_now == Tool.AREA:
		district.aim(_ground_point())
	elif tool_now != Tool.SELECT:
		_update_ghost()
	_painting = _painting and tool_now == Tool.PLACE and Input.is_mouse_button_pressed(BUTTON_LEFT)
	if _painting and _ghost.visible and problem == "":
		world.edit(0, _ghost_state)


func _update_ghost():
	var hit = _block_point() if world.catalog.is_stack(item_id) else _ground_point()
	_ghost.visible = hit != null
	if hit == null:
		return
	var at = world.snap(item_id, hit, _rotation, snap_enabled)
	_ghost_state = WorldObjects.make_state(item_id, at, _rotation, _color)
	problem = world.problem_with(_ghost_state, selected_uid if tool_now == Tool.MOVE else 0)
	_ghost.translation = at
	_ghost.rotation_degrees.y = _rotation
	var material = _ok_material if problem == "" else _bad_material
	_ghost_model.material_overlay = material
	_ghost_base.material_override = material


func _refresh_ghost():
	_ghost_model.mesh = world.catalog.model(item_id, _color).mesh
	(_ghost_base.mesh).size = world.catalog.footprint(item_id)
	_update_ghost()


func _leave_tool():
	if tool_now == Tool.AREA:
		cancel()
		return
	if tool_now == Tool.MOVE:
		world.lift(selected_uid, false)
	var keep = selected_uid
	cancel()
	_select(keep)


func _take_from_selected():
	var state = selected_state()
	item_id = state["item"]
	_rotation = state["rotation"]
	_color = int(state["color"])


func _edit_selected(change):
	if selected_uid == 0:
		return
	var state = selected_state().duplicate(true)
	change.run([state])
	var reason = world.problem_with(state, selected_uid)
	if reason != "":
		emit_signal("message", reason, true)
	else:
		world.edit(selected_uid, state)


func _step_for(id: String):
	return 90.0 if world.catalog.is_grid(id) else 15.0


func _on_world_changed():
	if not world.objects.has(selected_uid):
		selected_uid = 0
	if tool_now == Tool.SELECT:
		_select(selected_uid)
	emit_signal("changed")


func _select(uid: int):
	selected_uid = uid
	_marker.visible = uid != 0
	if uid == 0:
		return
	var object = world.objects[uid]
	(_marker.mesh).size = world.catalog.footprint(object.state["item"]) + Vector2(0.5, 0.5)
	_marker.translation = object.translation + Vector3.UP * 0.13
	_marker.rotation = object.rotation


## The mouse, or the screen centre when a gamepad is in use.
func _aim():
	var viewport = get_viewport()
	return viewport.get_visible_rect().size * 0.5 if not GameInput.pointing else viewport.get_mouse_position()


func _ground_point():
	var camera = camera_rig.camera
	return Plane(Vector3.UP, 0.0).intersects_ray(camera.project_ray_origin(_aim()), camera.project_ray_normal(_aim()))


## Where the next block goes: on or beside the block one looks at, or on the
## ground. While dragging, the row keeps its height.
func _block_point():
	var camera = camera_rig.camera
	var from = camera.project_ray_origin(_aim())
	var along = camera.project_ray_normal(_aim())
	if _painting:
		return Plane(Vector3.UP, _paint_height).intersects_ray(from, along)
	var hit = get_world().direct_space_state.intersect_ray(from, from + along * 300.0, [], PlacedObject.PICK_LAYER, false, true)
	if not hit.empty():
		var object = hit["collider"].get_parent()
		if object.uid != (selected_uid if tool_now == Tool.MOVE else 0) and world.catalog.is_stack(object.state["item"]):
			var at = object.translation
			var out = hit["normal"]
			if out.y > 0.5:
				return at + Vector3.UP
			if out.y < -0.5:
				return at + Vector3.DOWN
			return at + (Vector3(sign(out.x), 0, 0) if abs(out.x) > abs(out.z) else Vector3(0, 0, sign(out.z)))
	return _ground_point()


func _pick():
	var camera = camera_rig.camera
	var from = camera.project_ray_origin(_aim())
	var to = from + camera.project_ray_normal(_aim()) * 300.0
	var hit = get_world().direct_space_state.intersect_ray(from, to, [], PlacedObject.PICK_LAYER, false, true)
	if hit.empty():
		return 0
	return ((hit["collider"]).get_parent()).uid


func _refresh_grid():
	if _grid != null:
		_grid.visible = active and snap_enabled


func _build_grid():
	var lines = []
	var area = world.build_area
	var x = area.position.x
	while x <= area.end.x:
		lines.append_array([Vector3(x, 0, area.position.y), Vector3(x, 0, area.end.y)])
		x += WorldObjects.CELL
	var z = area.position.y
	while z <= area.end.y:
		lines.append_array([Vector3(area.position.x, 0, z), Vector3(area.end.x, 0, z)])
		z += WorldObjects.CELL
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PoolVector3Array(lines)
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arrays)
	_grid = MeshInstance.new()
	_grid.mesh = mesh
	_grid.material_override = _overlay(Color(1, 1, 1, 0.3))
	_grid.translation.y = 0.04
	add_child(_grid)


static func _overlay(color: Color):
	var material = SpatialMaterial.new()
	material.flags_unshaded = true
	material.flags_transparent = true
	material.albedo_color = color
	return material


func _fn_build_controller0(state, direction):
	state["rotation"] = wrapf(state["rotation"] + _step_for(state["item"]) * direction, 0.0, 360.0)
	var at = JsonData.to_vec3(state["position"])
	state["position"] = JsonData.from_vec3(world.snap(state["item"], at, state["rotation"], false))


func _fn_build_controller1(state):
	state["color"] = (int(state["color"]) + 1) % world.catalog.color_count(state["item"])
