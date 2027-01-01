class_name WorldObjects
extends Spatial
## Every editable object in a world: validation, edits, undo/redo, save data.
##
## An edit replaces the state of one uid; an empty state means "does not exist".
## Place, move, rotate, recolour, duplicate and delete are all that one operation.

signal changed
## What was changed here, as [uid, state], for the other console.
signal took(ops)

const CELL = 2.0
const HISTORY_LIMIT = 100
## Blocks have a limit of their own, so a big house leaves room for a town.
const MAX_BLOCKS = 1500
const MAX_LEVEL = 15
## Side of the squares in which neighbours are looked up.
const BIN = 16.0

var catalog
var build_area = Rect2()
## A second piece of land to build on, away from the town.
var spare_area = Rect2()
var max_objects: int = 400
## Returns ground height for (x, z).
var ground = Cb.new(self, "_fn_world_objects0", [])
## Characters that must not be built over.
var characters: Array = []

var objects = {}
var chunks = ObjectChunks.new()
## Keeps the one national landmark unique; may be null.
var landmarks
var _next_uid: int = 1
var _undo: Array = []
var _redo: Array = []
## Square -> {uid: true}, by where the middle of an object is.
var _bins = {}
## How many of them are blocks.
var _blocks: int = 0
var _longest_reach: float = 0.0
var _by_camera = {}
## The text that is being put together, or null.
var _writing = null


func _init():
	add_child(chunks)


static func make_state(item_id: String, at: Vector3, rotation_deg: float, color: int):
	return {"item": item_id, "position": JsonData.from_vec3(at),
			"rotation": wrapf(rotation_deg, 0.0, 360.0), "color": color}


## Position after grid snapping. Grid items always snap; free items when asked.
func snap(item_id: String, at: Vector3, rotation_deg: float, snap_free: bool):
	var p = at
	var item: Dictionary = catalog.items[item_id]
	if item.has("grid"):
		var step: float = item["grid"]
		var offset: Array = item["grid_offset"]
		p.x = stepify(at.x - float(offset[0]), step) + float(offset[0])
		p.z = stepify(at.z - float(offset[1]), step) + float(offset[1])
	elif catalog.is_grid(item_id):
		var size = catalog.footprint(item_id)
		if is_equal_approx(abs(sin(deg2rad(rotation_deg))), 1.0):
			size = Vector2(size.y, size.x)
		p.x = _snap_axis(at.x, size.x)
		p.z = _snap_axis(at.z, size.y)
	elif snap_free:
		p.x = stepify(at.x, CELL * 0.5)
		p.z = stepify(at.z, CELL * 0.5)
	var floor_now = ground.run([p.x, p.z])
	p.y = floor_now
	if catalog.is_stack(item_id):
		p.y += clamp(round(at.y - floor_now), 0.0, MAX_LEVEL)
	return p


func _snap_axis(value: float, size: float):
	var odd_cells = int(round(size / CELL)) % 2 == 1
	var offset = CELL * 0.5 if odd_cells else 0.0
	return stepify(value - offset, CELL) + offset


## Empty when the state may be placed, otherwise the reason to show.
## `ignored` holds more uids that are about to leave.
func problem_with(state: Dictionary, ignore_uid: int = 0, ignored: Dictionary = {}):
	if is_landmark(state["item"]):
		var why = landmarks.problem_with(state, ignore_uid)
		if why != "":
			return why
	elif ignore_uid == 0 and ignored.empty() and _count(catalog.is_stack(state["item"])) >= _limit(state["item"]):
		return U.t("Batas %d objek tercapai") % _limit(state["item"])
	var corners = _corners(state)
	if not is_inside(state):
		return "Di luar area bangun"
	var layer = _layer(state)
	var here_now = JsonData.to_vec3(state["position"])
	var stacks = catalog.is_stack(state["item"])
	var own_reach = catalog.footprint(state["item"]).length() * 0.5
	for uid in near(here_now, own_reach):
		if uid == ignore_uid or ignored.has(uid):
			continue
		var other: Dictionary = (objects[uid]).state
		var apart = objects[uid].translation - here_now
		if stacks and abs(apart.y) > 0.9 and catalog.is_stack(other["item"]):
			continue
		if Vector2(apart.x, apart.z).length() > own_reach + objects[uid].reach:
			continue
		if _overlap(corners, _corners(other)) and (_layers_conflict(layer, _layer(other)) and not _stands_on_road(state["item"], other["item"]) or _blocks_ramp(state, other) or _blocks_ramp(other, state)):
			return U.t("Terhalang %s") % U.t(catalog.items[other["item"]]["name"])
	if layer == "structure" or layer == "prop":
		var here = PoolVector2Array(corners)
		for character in characters:
			var away = character.global_translation - here_now
			if Vector2(away.x, away.z).length() > own_reach + CountryballVisual.RADIUS or stacks and (away.y < -1.1 or away.y > 0.95):
				continue
			var at = Vector2(character.global_translation.x, character.global_translation.z)
			if Geometry.is_point_in_polygon(at, here) or _distance_to_edges(at, corners) < CountryballVisual.RADIUS:
				return "Ada Countryball di sini"
	return ""


## Every placed thing of this kind.
func kinds_of(item: String):
	var result = []
	for uid in objects:
		if objects[uid].state["item"] == item:
			result.append(uid)
	return result


## Uids of everything that could come within `reach` of a place.
func near(at: Vector3, reach: float):
	var result = []
	var span = reach + _longest_reach
	for x in range(U.floori((at.x - span) / BIN), U.floori((at.x + span) / BIN) + 1):
		for z in range(U.floori((at.z - span) / BIN), U.floori((at.z + span) / BIN) + 1):
			var bin = _bins.get(Vector2(x, z))
			if bin != null:
				result.append_array(bin.keys())
	return result


## Objects around the camera step aside; the others need no attention.
func update_for_camera(eye: Vector3):
	var now = {}
	for uid in near(eye, 1.0):
		now[uid] = true
	for uid in _by_camera:
		now[uid] = true
	_by_camera.clear()
	for uid in now:
		if objects.has(uid):
			objects[uid].update_for_camera(eye)
			if objects[uid].is_inside():
				_by_camera[uid] = true


## Shows or hides one object while it is being moved.
func lift(uid: int, on: bool):
	if objects.has(uid):
		chunks.set_apart(objects[uid], on)
		objects[uid].visible = not on


func is_landmark(item_id):
	return landmarks != null and landmarks.is_landmark(item_id)


func is_inside(state: Dictionary):
	return U.all(_corners(state), Cb.new(self, "_fn_world_objects1", []))


## Applies a validated edit and records it. Returns the uid, or 0 when the edit
## would duplicate or remove the national landmark.
func edit(uid: int, after: Dictionary):
	if after.empty():
		if objects.has(uid) and is_landmark((objects[uid]).state["item"]):
			return 0
	elif is_landmark(after["item"]) and landmarks.problem_with(after, uid) != "":
		return 0
	return edit_many([[uid, after]])[0]


## Applies several validated edits, each [uid, state], as one step to undo.
## `joined` adds them to the last step, for a brush that is drawn along.
func edit_many(edits: Array, joined = false):
	var step = []
	var uids = []
	for change in edits:
		var uid: int = change[0]
		if uid == 0:
			uid = _next_uid
			_next_uid += 1
		var before: Dictionary = (objects[uid]).state if objects.has(uid) else {}
		step.append({"uid": uid, "before": before, "after": change[1]})
		uids.append(uid)
	if joined and not _undo.empty():
		_undo[-1].append_array(step)
	else:
		_undo.append(step)
	if _undo.size() > HISTORY_LIMIT:
		_undo.pop_front()
	_redo.clear()
	_take(step, "after")
	emit_signal("changed")
	return uids


## The object that was made last.
func last_uid():
	return _next_uid - 1


## A driven vehicle that was parked somewhere else: not a step to undo.
func move_quietly(uid: int, state: Dictionary):
	if objects.has(uid):
		_apply(uid, state)
		emit_signal("took", [[uid, state]])
		emit_signal("changed")


## Changes that the other console made; they are not a step to undo here.
func take_from_afar(ops: Array):
	for op in ops:
		if objects.has(op[0]):
			_apply(op[0], {})
	for op in ops:
		_apply(op[0], op[1])
	emit_signal("changed")


## The world of a friend: every object keeps the number it has there.
func load_shared(entries: Array, first_free: int):
	load_from([])
	for entry in entries:
		if typeof(entry) == TYPE_ARRAY and entry.size() == 2 and typeof(entry[0]) == TYPE_INT and entry[0] > 0:
			var state = _sanitize(entry[1])
			if not state.empty():
				_apply(entry[0], state)
	_next_uid = first_free
	emit_signal("changed")


func undo():
	return _step(_undo, _redo, "before")


func redo():
	return _step(_redo, _undo, "after")


func can_undo():
	return not _undo.empty()


func can_redo():
	return not _redo.empty()


func to_save():
	var result = []
	for uid in objects:
		uid = int(uid)
		var state = (objects[uid]).state
		# The landmark has its own record in the save.
		if not is_landmark(state["item"]):
			result.append(state)
	return result


## The same as text. Only what changed since the last time is written anew.
func to_text():
	var result = PoolStringArray()
	for object in objects.values():
		if is_landmark(object.state["item"]):
			continue
		if object.text == "":
			object.text = JSON.print(object.state)
		result.append(object.text)
	return "[" + ",".join(result) + "]"


## `to_text` over several frames: begin, then step until it gives the text. An
## edit in between makes it "", and one has to begin again.
func begin_text():
	_writing = {"all": objects.values(), "at": 0, "parts": []}


func step_text(many: int):
	if _writing == null:
		return ""
	var all = _writing["all"]
	var from = _writing["at"]
	var to = U.mini(from + many, all.size())
	var part = PoolStringArray()
	for i in range(from, to):
		var object = all[i]
		if is_landmark(object.state["item"]):
			continue
		if object.text == "":
			object.text = JSON.print(object.state)
		part.append(object.text)
	if part.size() > 0:
		_writing["parts"].append(part.join(","))
	_writing["at"] = to
	if to < all.size():
		return null
	var result = "[" + PoolStringArray(_writing["parts"]).join(",") + "]"
	_writing = null
	return result


## Replaces the whole world. Entries that are malformed or unknown to this
## version are skipped; returns how many were skipped.
func load_from(entries: Array):
	for uid in objects.keys():
		uid = int(uid)
		_apply(uid, {})
	_undo.clear()
	_redo.clear()
	var skipped: int = 0
	for entry in entries:
		if typeof(entry) == TYPE_DICTIONARY and is_landmark((entry).get("item")):
			continue  # only its own record may bring a landmark back
		var state = _sanitize(entry)
		if state.empty() or _count(catalog.is_stack(state["item"])) >= _limit(state["item"]):
			skipped += 1
			continue
		_apply(_next_uid, state)
		_next_uid += 1
	emit_signal("changed")
	return skipped


## Only for LandmarkManager, after it has checked the record of the save.
func restore_landmark(state: Dictionary):
	_apply(_next_uid, state)
	_next_uid += 1
	emit_signal("changed")


## Objects that count towards the limit; the landmark is always welcome.
func _count(blocks = false):
	return _blocks if blocks else objects.size() - _blocks - int(landmarks != null and landmarks.uid != 0)


func _limit(item_id: String):
	return MAX_BLOCKS if catalog.is_stack(item_id) else max_objects


## Room for these states as well?
func has_room(states: Array):
	var blocks = 0
	for state in states:
		blocks += int(catalog.is_stack(state["item"]))
	return _count(true) + blocks <= MAX_BLOCKS and _count() + states.size() - blocks <= max_objects


func _sanitize(entry):
	if not typeof(entry) == TYPE_DICTIONARY:
		return {}
	var data: Dictionary = entry
	if not catalog.items.has(data.get("item")):
		return {}
	var at = JsonData.to_vec3(data.get("position"), Vector3.INF)
	var turn = data.get("rotation", 0.0)
	var color = data.get("color", 0)
	if not U.fin(at) or not (typeof(turn) == TYPE_REAL or typeof(turn) == TYPE_INT) or not (typeof(color) == TYPE_REAL or typeof(color) == TYPE_INT):
		return {}
	return make_state(data["item"], at, float(turn), posmod(int(color), catalog.color_count(data["item"])))


func _step(from: Array, to: Array, key: String):
	if from.empty():
		return false
	var step: Array = from.pop_back()
	to.append(step)
	_take(step, key)
	emit_signal("changed")
	return true


## Everything leaves before anything arrives, as places may be exchanged.
func _take(step: Array, key: String):
	for change in step:
		if objects.has(change["uid"]) and not is_landmark(objects[change["uid"]].state["item"]):
			_apply(change["uid"], {})
	# A joined step may name one object twice; backwards it ends as it began.
	for i in step.size():
		var change = step[i if key == "after" else step.size() - 1 - i]
		_apply(change["uid"], change[key])
	var ops = []
	for change in step:
		ops.append([change["uid"], objects[change["uid"]].state if objects.has(change["uid"]) else {}])
	emit_signal("took", ops)


func _apply(uid: int, state: Dictionary):
	_writing = null
	if objects.has(uid):
		var old = objects[uid]
		if is_landmark(old.state["item"]):
			landmarks.on_applied(uid, {})
		objects.erase(uid)
		_blocks -= int(catalog.is_stack(old.state["item"]))
		_bins[_bin(old)].erase(uid)
		chunks.remove(old)
		remove_child(old)
		old.queue_free()
	if not state.empty():
		var object = PlacedObject.new()
		object.setup(uid, state, catalog)
		objects[uid] = object
		_blocks += int(catalog.is_stack(state["item"]))
		add_child(object)
		_longest_reach = max(_longest_reach, object.reach)
		if not _bins.has(_bin(object)):
			_bins[_bin(object)] = {}
		_bins[_bin(object)][uid] = true
		chunks.add(object)
		if is_landmark(state["item"]):
			landmarks.on_applied(uid, state)


func _bin(object):
	return Vector2(U.floori(object.translation.x / BIN), U.floori(object.translation.z / BIN))


func _layer(state: Dictionary):
	return catalog.items[state["item"]]["layer"]


const OVER = ["bridge", "overhead"]
const UNDER = ["road", "pavement", "water"]


## Props may stand on pavement, and a guideway may span roads and pavement;
## everything else needs its own ground.
func _layers_conflict(a: String, b: String):
	if a in OVER or b in OVER:
		return not (a in UNDER or b in UNDER)
	return not ((a == "prop" and b == "pavement") or (a == "pavement" and b == "prop"))


## Cones, fences and signs of road works belong on the road itself. Not on
## rails or a runway, where nothing could go round them.
func _stands_on_road(a: String, b: String):
	for pair in [[a, b], [b, a]]:
		var under = catalog.items[pair[1]]
		if catalog.items[pair[0]].get("on_road", false) and under["layer"] == "road" and under["category"] == "road" and under.get("tile", "") != "railway":
			return true
	return false


## A bridge only leaves room below its level part.
func _blocks_ramp(bridge: Dictionary, other: Dictionary):
	var item = catalog.items[bridge["item"]]
	if item["layer"] != "bridge":
		return false
	# Two roads cannot cross on one tile, not even one above the other.
	if catalog.items[other["item"]].has("tile"):
		return true
	var clear = float(item["clear"])
	var length = catalog.footprint(bridge["item"]).y
	var ramp = (length - clear) * 0.5
	for side in [-1.0, 1.0]:
		if _overlap(_corners(bridge, Vector2(catalog.footprint(bridge["item"]).x, ramp), side * (clear + ramp) * 0.5), _corners(other)):
			return true
	return false


func _corners(state: Dictionary, size = null, along = 0.0):
	var at = JsonData.to_vec3(state["position"])
	var half = (catalog.footprint(state["item"]) if size == null else size) * 0.5
	var turn = -deg2rad(state["rotation"])
	var result: Array = []
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		result.append(Vector2(at.x, at.z) + (corner * half + Vector2(0, along)).rotated(turn))
	return result


## Separating-axis test; shapes that only touch do not overlap.
func _overlap(a: Array, b: Array):
	for shape in [a, b]:
		for i in 2:
			var axis = (shape[i + 1] - shape[i]).normalized()
			var ra = _project(a, axis)
			var rb = _project(b, axis)
			if ra.y <= rb.x + 0.01 or rb.y <= ra.x + 0.01:
				return false
	return true


func _project(points: Array, axis: Vector2):
	var low = INF
	var high = -INF
	for p in points:
		low = min(low, p.dot(axis))
		high = max(high, p.dot(axis))
	return Vector2(low, high)


func _distance_to_edges(point: Vector2, corners: Array):
	var best = INF
	for i in 4:
		best = min(best, point.distance_to(Geometry.get_closest_point_to_segment_2d(point, corners[i], corners[(i + 1) % 4])))
	return best


func _fn_world_objects0(_x: float, _z: float):
	return 0.0


func _fn_world_objects1(p):
	return build_area.grow(0.01).has_point(p) or spare_area.grow(0.01).has_point(p)
