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
## The eraser: whatever the pointer is drawn over goes, as long as it is of the
## kind that was touched first.
var eraser = false
var _rub_kind = ""
var _rub_from = Vector3.INF
var _rubbing = ""
## Where the pointer was the last time something was drawn or rubbed out.
var _trail = null
var _aim_now = null
var _drawn = []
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
	eraser = false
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


## Turns the eraser on or off.
func toggle_eraser():
	var on = not eraser
	_leave_tool()
	_select(0)
	eraser = on
	emit_signal("changed")


## Marks the whole track that the selected piece belongs to.
func mark_track():
	var run = RailNetwork.run_of(selected_uid, world)
	_leave_tool()
	_select(0)
	tool_now = Tool.AREA
	district.start()
	district.mark(run)
	emit_signal("message", U.t("%d potong rel dipilih. Bisa dipindah, disalin, atau dihapus.") % district.uids.size(), false)
	emit_signal("changed")


## A piece of track is selected, so the colour button takes the whole line.
func on_track():
	return tool_now == Tool.SELECT and selected_uid != 0 and world.catalog.items[selected_state()["item"]].get("rail", false)


func cancel():
	eraser = false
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
			if get_parent().shared != null:
				Link.tell("zones", get_parent().zones.list)
			get_parent()._dirty = true
			emit_signal("message", U.t("Kawasan ini sekarang: %s") % U.t(name_now) if name_now != "" else "Kawasan ini tanpa nama lagi", false)
		return
	if has_landmark() or world.is_landmark(item_id):
		return
	if on_track():
		mark_track()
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


func color_now():
	return _color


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
		_rub_kind = _kind_of(selected_uid)
		_rub_from = _spot()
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
			if eraser:
				_start_rubbing("mouse")
			else:
				_start_drawing()
		return
	if event.is_action_pressed("build_confirm"):
		if eraser:
			_start_rubbing("build_confirm")
		elif tool_now == Tool.PLACE:
			_start_drawing()
		elif tool_now == Tool.SELECT and selected_uid != 0 and _pick() == selected_uid:
			start_move()
		else:
			confirm()
	elif event.is_action_pressed("build_erase"):
		toggle_eraser()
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
		var had = selected_uid
		delete_selected()
		if tool_now == Tool.SELECT and had != 0 and selected_uid == 0:
			_rubbing = "build_delete"  # held down, it goes on with the next ones
			_trail = _aim()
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
	if tool_now != Tool.SELECT or eraser:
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
	_painting = _painting and tool_now == Tool.PLACE and (Input.is_mouse_button_pressed(BUTTON_LEFT) or Input.is_action_pressed("build_confirm"))
	if _painting:
		_draw_on()
	if _rubbing != "":
		if tool_now == Tool.SELECT and (Input.is_mouse_button_pressed(BUTTON_LEFT) if _rubbing == "mouse" else Input.is_action_pressed(_rubbing)):
			_along(Cb.new(self, "_rub"))
		else:
			_rubbing = ""


## Puts something down; what is laid in rows goes on while the button is held.
func _start_drawing():
	var paints = tool_now == Tool.PLACE and world.catalog.items[item_id].get("paint", false)
	var before = world.objects.size()
	confirm()
	_paint_height = _ghost_state["position"][1] if not _ghost_state.empty() else 0.0
	_painting = paints and tool_now == Tool.PLACE
	_trail = _aim()
	_drawn = []
	if _painting and world.objects.size() > before:
		_drawn = [world.last_uid(), _ghost_state]


func _draw_on():
	_along(Cb.new(self, "_draw"))
	_update_ghost()


func _draw():
	_update_ghost()
	if not _ghost.visible:
		return
	if world.catalog.items[item_id].get("rail", false) and not _drawn.empty():
		# Track runs the way the hand goes.
		var way = JsonData.to_vec3(_ghost_state["position"]) - JsonData.to_vec3(_drawn[1]["position"])
		if max(abs(way.x), abs(way.z)) < 1.9:
			return
		_rotation = 90.0 if abs(way.x) > abs(way.z) else 0.0
		_update_ghost()
		if _drawn.size() == 2 and fposmod(_drawn[1]["rotation"], 180.0) != _rotation:
			var first = _drawn[1].duplicate(true)
			first["rotation"] = _rotation
			world.edit_many([[_drawn[0], first]], true)
			_drawn[1] = first
			_update_ghost()
	if problem == "":
		var joined = not _drawn.empty()
		world.edit_many([[0, _ghost_state]], joined)
		_drawn = [world.last_uid(), _ghost_state, true]


func _start_rubbing(by: String):
	_rubbing = by
	_rub_kind = ""
	_rub_from = Vector3.INF
	_trail = _aim()
	_rub()


## Things of one kind are rubbed out together: track with track, else the same item.
func _kind_of(uid: int):
	var item = world.catalog.items[world.objects[uid].state["item"]]
	return "rail" if item.get("rail", false) else item["id"]


func _spot():
	var at = _ground_point()
	return at if at != null else Vector3.INF


func _rub():
	# Held still, it does not dig through what lies below or behind.
	var here = _spot()
	if _rub_kind != "" and (not U.fin(here) or not U.fin(_rub_from)):
		if U.fin(here):
			_rub_from = here
		return  # towards the sky; no reckoning with endless numbers
	if _rub_kind != "" and here.distance_to(_rub_from) < 0.4:
		return
	var uid = _pick(_rub_kind)
	if uid == 0 or uid == world.landmarks.uid:
		return
	var first = _rub_kind == ""
	_rub_kind = _kind_of(uid)
	_rub_from = here
	world.edit_many([[uid, {}]], not first)


## Runs something at every place the pointer has passed since the last frame.
func _along(what):
	var to = _aim()
	var from = _trail if _trail != null else to
	_trail = to
	var steps = U.clampi(int(from.distance_to(to) / 14.0) + 1, 1, 24)
	for i in range(1, steps + 1):
		_aim_now = from.linear_interpolate(to, float(i) / steps)
		what.run([])
	_aim_now = null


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
	if _aim_now != null:
		return _aim_now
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


## The object one points at, or 0. With `kind` only things of that kind count.
## A box round a tree or a station also covers what stands beside it, so the
## first object whose shape is really met is the one that is meant.
func _pick(kind = ""):
	var camera = camera_rig.camera
	var from = camera.project_ray_origin(_aim())
	var along = camera.project_ray_normal(_aim())
	var passed = []
	var nearest = 0
	for i in 8:
		var hit = get_world().direct_space_state.intersect_ray(from, from + along * 300.0, passed, PlacedObject.PICK_LAYER, false, true)
		if hit.empty():
			break
		passed.append(hit["collider"])
		var object = hit["collider"].get_parent()
		if kind != "":
			if _kind_of(object.uid) == kind and (object.is_flat or object.is_hit(from, along)):
				return object.uid
			continue
		if nearest == 0:
			nearest = object.uid
		if object.is_hit(from, along):
			return object.uid
	return nearest


func _refresh_grid():
	if _grid != null:
		_grid.visible = active and snap_enabled


func _build_grid():
	var lines = []
	for area in [world.build_area, world.spare_area]:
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
