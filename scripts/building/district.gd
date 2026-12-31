class_name District
extends Spatial
## Several objects at once: mark an area, then move, copy, turn or delete what
## stands in it. Every change is one step to undo. The landmark never joins in.

enum Step { FIRST, SECOND, CHOSEN, CARRY }

const LIMIT = 160
## Areas move in the squares of the roads, so that streets still meet.
const TILE = 4.0

var world
var step = Step.FIRST
var uids = []
## Copies stay in hand; a move ends when it is put down.
var copying = false
var problem = ""

## The marked area on the ground.
var area = Rect2()

var _corner = Vector3.ZERO
var _frame
var _pivot = Vector3.ZERO
var _turn = 0
var _states = []
var _places = []
var _models = []
var _bases = []
var _shown = Vector3.INF
var _good
var _bad
## Kept to paste again: the states and their middle.
var kept = []
var kept_pivot = Vector3.ZERO


func setup(objects, good, bad, frame_material):
	world = objects
	_good = good
	_bad = bad
	_frame = MeshInstance.new()
	_frame.mesh = PlaneMesh.new()
	_frame.mesh.size = Vector2.ONE
	_frame.material_override = frame_material
	_frame.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_frame.visible = false
	add_child(_frame)


func start():
	drop()
	step = Step.FIRST
	uids = []


## Leaves everything as it is.
func stop():
	drop()
	uids = []
	_frame.visible = false


## Takes these objects as the marked ones, wherever they stand.
func mark(chosen: Array):
	drop()
	uids = chosen.slice(0, LIMIT - 1) if chosen.size() > LIMIT else chosen
	var edits = []
	for uid in uids:
		edits.append([uid, world.objects[uid].state])
	_frame_round(edits)
	area = Rect2(_frame.translation.x - _frame.scale.x * 0.5, _frame.translation.z - _frame.scale.z * 0.5, _frame.scale.x, _frame.scale.z)
	step = Step.CHOSEN


## Shows the area under the pointer.
func aim(at):
	if at == null:
		return
	if step == Step.FIRST:
		_show_frame(at, at)
	elif step == Step.SECOND:
		_show_frame(_corner, at)
	elif step == Step.CARRY:
		_carry_to(at)


## Returns something to tell the player, or "".
func press(at):
	if at == null:
		return ""
	match step:
		Step.FIRST:
			_corner = at
			step = Step.SECOND
		Step.SECOND:
			uids = _within(_corner, at)
			if uids.size() > LIMIT:
				uids = []
				step = Step.FIRST
				return U.t("Terlalu banyak. Paling banyak %d benda sekaligus.") % LIMIT
			_show_frame(_corner, at)
			area = Rect2(min(_corner.x, at.x), min(_corner.z, at.z), max(abs(at.x - _corner.x), 1.2), max(abs(at.z - _corner.z), 1.2))
			step = Step.CHOSEN
		Step.CARRY:
			_carry_to(at)
			if problem != "":
				return problem
			var edits = []
			for i in _places.size():
				edits.append([0 if copying else uids[i], _places[i]])
			if copying:
				world.edit_many(edits)
				_shown = Vector3.INF
			else:
				drop()
				world.edit_many(edits)
				step = Step.CHOSEN
				_frame_round(edits)
	return ""


## One step back. False when there was nothing to leave.
func back():
	match step:
		Step.SECOND:
			step = Step.FIRST
			return true
		Step.CHOSEN:
			step = Step.FIRST
			uids = []
			return true
		Step.CARRY:
			drop()
			step = Step.CHOSEN if not uids.empty() else Step.FIRST
			return true
	return false


func take(copy: bool):
	if step != Step.CHOSEN or uids.empty():
		return
	var states = []
	for uid in uids:
		if world.objects.has(uid):
			states.append(world.objects[uid].state.duplicate(true))
	copying = copy
	if copy:
		kept = states
	_hold(states)
	if copy:
		kept_pivot = _pivot
	if not copy:
		for uid in uids:
			world.lift(uid, true)


## Takes up what was copied last, also in another part of town.
func paste():
	if kept.empty():
		return false
	drop()
	uids = []
	copying = true
	_hold(kept)
	return true


func turn():
	if step == Step.CHOSEN:
		take(false)
	if step == Step.CARRY:
		_turn = (_turn + 1) % 4
		_shown = Vector3.INF


func remove():
	if step != Step.CHOSEN:
		return 0
	var edits = []
	for uid in uids:
		if world.objects.has(uid):
			edits.append([uid, {}])
	world.edit_many(edits)
	uids = []
	step = Step.FIRST
	return edits.size()


## Lets go of what is in the hand.
func drop():
	for node in _models + _bases:
		node.queue_free()
	_models = []
	_bases = []
	_places = []
	_states = []
	problem = ""
	if step == Step.CARRY and not copying:
		for uid in uids:
			world.lift(uid, false)


func _hold(states: Array):
	_states = states
	_turn = 0
	_shown = Vector3.INF
	var low = Vector3(INF, 0, INF)
	var high = Vector3(-INF, 0, -INF)
	for state in states:
		var at = JsonData.to_vec3(state["position"])
		low = Vector3(min(low.x, at.x), 0, min(low.z, at.z))
		high = Vector3(max(high.x, at.x), 0, max(high.z, at.z))
		var model = MeshInstance.new()
		model.mesh = world.catalog.model(state["item"], int(state["color"])).mesh
		model.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(model)
		_models.append(model)
		var base = MeshInstance.new()
		base.mesh = PlaneMesh.new()
		base.mesh.size = world.catalog.footprint(state["item"])
		base.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(base)
		_bases.append(base)
	_pivot = _tile((low + high) * 0.5)
	step = Step.CARRY
	_frame.visible = false


## The middle of the road square at a place. Turning about it by a quarter
## brings roads onto roads again.
static func _tile(at: Vector3):
	return Vector3(stepify(at.x, TILE), 0.0, stepify(at.z - 2.0, TILE) + 2.0)


func _carry_to(at: Vector3):
	var to = _tile(at)
	if to == _shown:
		return
	_shown = to
	_places = []
	problem = ""
	var leaving = {}
	if not copying:
		for uid in uids:
			leaving[uid] = true
	if copying and not world.has_room(_states):
		problem = U.t("Batas %d objek tercapai") % world.max_objects
	var angle = _turn * 90.0
	for i in _states.size():
		var state = _states[i].duplicate(true)
		var away = JsonData.to_vec3(state["position"]) - _pivot
		for n in _turn:
			away = Vector3(away.z, 0.0, -away.x)
		var place = to + away
		place.y = world.ground.run([place.x, place.z])
		if world.catalog.is_stack(state["item"]):
			var old = JsonData.to_vec3(state["position"])
			place.y += round(old.y - world.ground.run([old.x, old.z]))
		state = WorldObjects.make_state(state["item"], place, float(state["rotation"]) + angle, int(state["color"]))
		var why = world.problem_with(state, 0, leaving)
		if why != "" and problem == "":
			problem = why
		_places.append(state)
		_models[i].translation = place
		_models[i].rotation_degrees.y = state["rotation"]
		_bases[i].translation = place + Vector3.UP * 0.15
		_bases[i].rotation_degrees.y = state["rotation"]
		_bases[i].material_override = _good if why == "" else _bad


func _within(a: Vector3, b: Vector3):
	var area = Rect2(min(a.x, b.x), min(a.z, b.z), abs(a.x - b.x), abs(a.z - b.z)).grow(0.1)
	var result = []
	for uid in world.objects:
		var object = world.objects[uid]
		if area.has_point(Vector2(object.translation.x, object.translation.z)) and not world.is_landmark(object.state["item"]):
			result.append(uid)
	return result


func _frame_round(edits: Array):
	var low = Vector3(INF, 0, INF)
	var high = Vector3(-INF, 0, -INF)
	for change in edits:
		var at = JsonData.to_vec3(change[1]["position"])
		low = Vector3(min(low.x, at.x), 0, min(low.z, at.z))
		high = Vector3(max(high.x, at.x), 0, max(high.z, at.z))
	_show_frame(low, high)


func _show_frame(a: Vector3, b: Vector3):
	_frame.visible = true
	_frame.translation = (a + b) * 0.5 + Vector3.UP * 0.17
	_frame.scale = Vector3(max(abs(a.x - b.x), 1.2), 1.0, max(abs(a.z - b.z), 1.2))
