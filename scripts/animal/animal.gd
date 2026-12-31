class_name Animal
extends KinematicBody
## One village animal. It keeps to open ground off the roads, so traffic never
## has to deal with it. States: idle, walk, eat, sleep, flee, follow, petted.

const SOUND_RANGE = 26.0

var type = {}
var state = "idle"
var home = Vector3.ZERO
var manager
## The ball on its back, or null; then it goes where that one wants.
var rider
var kneeling = false
var _left: float = 0.5
var _path: Array = []
var _then = "idle"
var _stride: float = 0.0
var _pose = {"head": 0.0, "low": 0.0}
var _call_in: float = 5.0
var _blocked: float = 0.0
var _fed: float = 0.0
var _model
var _head
var _legs: Array = []
var _label
func setup(new_type: Dictionary, owner_manager):
	type = new_type
	manager = owner_manager
	home = JsonData.to_vec3(type["home"])
	collision_layer = 0
	collision_mask = 0
	var parts = AnimalLibrary.parts(type["model"])
	_model = Spatial.new()
	_model.scale = Vector3.ONE * float(type["scale"])
	add_child(_model)
	_part(_model, parts["body"], Vector3.ZERO)
	_head = _part(_model, parts["head"], parts["neck"])
	for hip in parts["hips"]:
		_legs.append(_part(_model, parts["leg"], hip))
	if type.has("solid"):
		collision_layer = 16
		var box = BoxShape.new()
		box.extents = (JsonData.to_vec3(type["solid"])) * 0.5
		var shape = CollisionShape.new()
		shape.shape = box
		shape.translation.y = box.extents.y
		add_child(shape)
	_label = Label3D.new()
	_label.font = U.font(30, 3)
	_label.pixel_size = 0.0075
	_label.modulate = UiTheme.CREAM
	_label.outline_modulate = UiTheme.INK
	_label.billboard = SpatialMaterial.BILLBOARD_ENABLED
	_label.translation.y = float(type["height"]) + 0.45
	add_child(_label)
	_call_in = rand_range(4.0, 14.0)


func place(at: Vector3):
	global_translation = at
	rotation.y = randf() * TAU
	_begin("idle", 1.0)


func radius():
	return type["radius"]


## The player strokes the animal.
func pet(who = null):
	_path.clear()
	_begin("petted", 4.0)
	_look_at((who if who != null else manager.player).global_translation, 1.0)
	speak()


func speak():
	_call_in = rand_range(9.0, 26.0)
	if type.has("sound"):
		manager.emit_signal("sound", type["sound"], global_translation)


## Ground was built over or a road came through: hop to open ground.
func on_world_changed():
	if rider != null:
		return
	if not manager.is_open(global_translation, type):
		var at = manager.open_spot(global_translation, type)
		if U.fin(at):
			global_translation = at
	_path.clear()
	_begin("idle", 0.5)


## Carries a rider at this speed. Its place is set by whoever steers.
func carry(delta: float, speed: float, eats: bool):
	_path.clear()
	state = "eat" if eats else "ridden"
	_call_in -= delta
	if _call_in <= 0.0:
		speak()
	_animate(delta, speed)


## How far the back goes up and down.
func sway():
	return _model.translation.y + abs(sin(_stride)) * 0.09


func let_go():
	rider = null
	kneeling = false
	_begin("idle", 3.0)


func feed():
	_path.clear()
	_begin("eat", 4.0)
	_fed = 4.0
	speak()


func tick(delta: float):
	_fed -= delta
	if rider != null:
		if is_instance_valid(rider):
			return
		let_go()
	_left -= delta
	_react()
	var speed: float = 0.0
	if not _path.empty():
		speed = _walk(delta)
	elif _left <= 0.0:
		_choose()
	_call_in -= delta
	if _call_in <= 0.0 and state != "sleep":
		speak()
	_animate(delta, speed)


func _react():
	var player = manager.player
	var away = global_translation - player.global_translation
	away.y = 0.0
	var fright: float = type.get("shy", 0.0)
	if state != "flee" and state != "petted" and away.length() < fright and player.velocity.length() > 5.5:
		var from = away.normalized() if away.length() > 0.1 else Vector3.RIGHT
		if _go("flee", global_translation + from.rotated(Vector3.UP, rand_range(-0.6, 0.6)) * 5.0, "idle"):
			speak()


func _choose():
	if state == "walk" and _then != "idle":
		_begin(_then, rand_range(5.0, 10.0))
		return
	if manager.is_night():
		_begin("sleep", rand_range(12.0, 20.0))
		return
	if manager.is_raining() and state != "sleep":
		var dry = manager.shelter_near(self)
		if U.fin(dry) and dry.distance_to(global_translation) > 1.5 and _go("walk", dry, "sleep"):
			return
		_begin("sleep" if type.get("naps", false) else "idle", 8.0)
		return
	var to_player = manager.player.global_translation - global_translation
	if type.get("curious", false) and to_player.length() < 9.0 and to_player.length() > 2.5 and randf() < 0.45 \
			and _go("follow", manager.player.global_translation - to_player.normalized() * 1.6, "idle"):
		return
	var roll = randf()
	if roll < 0.55:
		# Around home first; when that is built over, a few steps from here.
		var ways = 0
		for i in 10:
			var angle = randf() * TAU
			var middle = home if i < 5 else global_translation
			var goal = middle + Vector3(cos(angle), 0, sin(angle)) * rand_range(1.5, type["roam"] if i < 5 else 6.0)
			if not manager.is_open(goal, type):
				continue
			ways += 1
			if _go("walk", goal, "eat" if randf() < 0.6 else "idle"):
				return
			if ways >= 3:
				break
	if roll < 0.85:
		_begin("eat", rand_range(4.0, 9.0))
	elif type.get("naps", false):
		_begin("sleep", rand_range(8.0, 15.0))
	else:
		_begin("idle", rand_range(2.0, 5.0))


func _go(new_state: String, goal: Vector3, afterwards: String):
	var route = manager.route(global_translation, goal, type)
	if route.empty():
		return false
	_path = route
	_then = afterwards
	_begin(new_state, 0.0)
	return true


func _begin(new_state: String, seconds: float):
	state = new_state
	_left = seconds


func _walk(delta: float):
	var speed: float = type["speed"]
	if state == "flee":
		speed *= 2.6
	var to = _path[0] - global_translation
	to.y = 0.0
	if to.length() < 0.15:
		_path.pop_front()
		if _path.empty():
			_left = 0.0
		return speed
	var direction = to.normalized()
	if manager.is_someone_at(global_translation + direction * (radius() + 0.5), self):
		_blocked += delta
		if _blocked > 2.5:
			_blocked = 0.0
			_path.clear()
			_begin("idle", rand_range(0.5, 2.0))
		return 0.0
	_blocked = 0.0
	_look_at(_path[0], delta * 5.0)
	global_translation += direction * min(speed * delta, to.length())
	global_translation.y = 0.0
	return speed


func _look_at(point: Vector3, weight: float):
	var to = point - global_translation
	if Vector2(to.x, to.z).length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), clamp(weight, 0.0, 1.0))


func _animate(delta: float, speed: float):
	var smooth = 1.0 - exp(-6.0 * delta)
	var bow: float = 0.0
	if state == "eat":
		bow = float(type["bow"]) + sin(Time.get_ticks_msec() * float(type["peck"])) * 0.18
	elif state == "sleep":
		bow = float(type["bow"]) * 0.45
	elif state == "petted":
		bow = 0.25 + sin(Time.get_ticks_msec() * 0.01) * 0.12
	_pose["head"] = lerp(_pose["head"], bow, smooth)
	_pose["low"] = lerp(_pose["low"], 1.0 if state == "sleep" else (0.8 if kneeling else 0.0), smooth * (1.4 if kneeling else 0.6))
	_head.rotation.x = -float(_pose["head"])
	_model.translation.y = -float(type["legs"]) * float(_pose["low"])
	_stride += delta * speed * float(type["stride"])
	for i in _legs.size():
		var swing = sin(_stride + (PI if i in [1, 2] else 0.0)) * 0.55 if speed > 0.0 else 0.0
		_legs[i].rotation.x = lerp(_legs[i].rotation.x, swing, smooth * 2.0 if speed > 0.0 else smooth)
		_legs[i].visible = float(_pose["low"]) < 0.6
	_label.text = "z Z z" if state == "sleep" else ("<3" if state == "petted" or _fed > 0.0 or rider != null and state == "eat" else "")


func _part(parent, mesh, at: Vector3):
	var node = MeshInstance.new()
	node.mesh = mesh
	node.translation = at
	parent.add_child(node)
	return node
