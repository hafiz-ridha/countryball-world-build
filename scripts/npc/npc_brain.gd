class_name NpcBrain
extends Spatial
## Decides what one resident does. An activity is a queue of steps:
##   {"walk": Vector3, "roll": bool}
##   {"act": emote or "", "seconds": float, "face": Vector3, "say": String}
##   {"chat": NpcBrain}
##   {"home": Vector3} at once, from where no way leads
## A walk may set "pace" to walk in step with others.

const ARRIVE = 0.55
const STUCK_SECONDS = 1.3

var profile = {}
var character
var manager
var activity = ""
## Placed object this resident is using, so nobody else picks it.
var claimed_uid: int = 0
var partner
## At a table, see TableCompany: the body stays where it is put.
var seated = false
var _steps: Array = []
var _step = {}
var _time_left: float = 0.0
var _path: Array = []
## Its turn to look for the way has yet to come.
var _waits = false
var _skipped: float = 0.0
var _stuck_time: float = 0.0
var _stuck_count: int = 0
var _last_position = Vector3.ZERO
var _line_index: int = 0
var _outfit = ""
var _speech_left: float = 0.0
var _speech
var _name_tag
var _dish
func setup(new_profile: Dictionary, body, owner_manager):
	profile = new_profile
	character = body
	manager = owner_manager
	character.speed_scale = float(profile["speed"])
	character.visual.set_face(profile.get("eyes", "round"), profile.get("brows", "none"), profile.get("cheeks", "none"))
	dress([])
	_speech = _label(34, UiTheme.INK, UiTheme.CREAM, 6)
	_speech.translation.y = 2.0
	_name_tag = _label(26, UiTheme.CREAM, UiTheme.INK)
	_name_tag.translation.y = 1.75
	_name_tag.text = profile["name"]
	_name_tag.visible = false


func is_available():
	return partner == null and activity in ["", "wander", "rest", "admire", "visit", "wait"]


## Also true far from the camera, where no movement keys are "pressed".
func is_walking():
	return _step.has("walk")


func start(new_activity: String, steps: Array):
	interrupt()
	activity = new_activity
	_steps = steps
	manager.dress(self)
	_next_step()


## Drops the current activity and frees everything it held.
func interrupt():
	var other = partner
	partner = null
	claimed_uid = 0
	activity = ""
	_time_left = rand_range(0.1, 0.5)
	_steps.clear()
	_step = {}
	_path.clear()
	_stop()
	character.visual.stop_emote()
	_carry("")
	character.facing = CountryballCharacter.NO_TURN
	if other != null and other.partner == self:
		other.interrupt()


## A dish in front of the resident. Nobody sees it from afar, so it is only
## made for those who are near.
func _carry(dish: String):
	if dish == "" or character.simplified:
		if _dish != null:
			_dish.visible = false
		return
	if _dish == null:
		_dish = MeshInstance.new()
		_dish.translation = Foods.PLACE
		_dish.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		character.visual.add_child(_dish)
	_dish.mesh = Foods.mesh(dish)
	_dish.visible = true


func say(text: String, seconds: float = 2.8):
	_speech.text = U.t(text)
	_speech_left = seconds


## Wears the usual accessories plus something for the occasion.
func dress(extra: Array):
	if str(extra) != _outfit:
		_outfit = str(extra)
		character.visual.set_accessories(profile["accessories"] + extra)


## Next line about this resident, introducing themselves first. Later lines may
## be about the moment instead.
func next_line(about_now: Array = []):
	if _line_index > 0 and not about_now.empty() and randf() < 0.6:
		return U.pick(about_now)
	var lines: Array = profile["lines"]
	var line: String = lines[_line_index % lines.size()]
	_line_index += 1
	return line


func show_name(on: bool):
	_name_tag.visible = on and _speech_left <= 0.0


## The world changed: keep going if possible, otherwise think again.
func on_world_changed():
	if claimed_uid != 0 and not manager.objects.objects.has(claimed_uid):
		interrupt()
	elif _step.has("walk"):
		# Only who finds the way built over looks for another.
		for point in _path:
			if not manager.nav.is_free(point):
				_begin_walk()
				return


func _physics_process(delta: float):
	global_translation = character.global_translation
	_speech_left -= delta
	_speech.visible = _speech_left > 0.0
	if _step.empty():
		_time_left -= delta
		if _time_left <= 0.0:
			_time_left = 0.5
			manager.choose_activity(self)
	elif _step.has("walk"):
		_walk(delta)
	else:
		_time_left -= delta
		if _time_left <= 0.0:
			_next_step()


func _next_step():
	_stop()
	character.visual.stop_emote()
	if _steps.empty():
		_carry("")
		var other = partner
		partner = null
		claimed_uid = 0
		activity = ""
		_step = {}
		_time_left = rand_range(0.3, 1.5)
		manager.dress(self)
		if other != null and other.partner == self:
			other.partner = null
		return
	_step = _steps.pop_front()
	_carry(_step.get("food", ""))
	if _step.has("walk"):
		_stuck_count = 0
		_begin_walk()
	elif _step.has("home"):
		# Back from where no way leads on foot.
		character.teleport(_step["home"] + Vector3.UP * 0.1)
		_time_left = 0.1
	elif _step.has("chat"):
		manager.begin_chat(self, _step["chat"])
	else:
		_time_left = _step["seconds"]
		if _step.has("face"):
			character.face_towards(_step["face"])
		if _step["act"] != "":
			character.visual.play_emote(_step["act"])
		if _step.get("flash", false):
			manager.flash(character)
		if _step.get("say", "") != "":
			say(_step["say"])


func _begin_walk():
	character.speed_scale = _step.get("pace", profile["speed"])
	# One search in a frame; the next resident has its turn a moment later.
	_waits = not manager.may_search()
	if _waits:
		_path = []
		_stop()
		return
	_path = manager.nav.path(character.global_translation, _step["walk"])
	_stuck_time = 0.0
	_last_position = character.global_translation
	character.facing = CountryballCharacter.NO_TURN
	if _path.empty():
		interrupt()


func _walk(delta: float):
	if _waits:
		_begin_walk()
		return
	if character.simplified:
		_walk_simplified(delta)
		return
	var here = Vector2(character.global_translation.x, character.global_translation.z)
	while not _path.empty() and here.distance_to(Vector2(_path[0].x, _path[0].z)) < (ARRIVE if _path.size() > 1 else 0.25):
		_path.pop_front()
	if _path.empty():
		_next_step()
		return
	if manager.gate_ahead(character.global_translation, _path[0]):
		_stop()
		_stuck_time = 0.0
		return
	var direction = character.global_translation.direction_to(_path[0])
	direction.y = 0.0
	# For a picture they stand close together on purpose.
	var aside = manager.avoidance(self, direction) if activity != "pose" else Vector3.ZERO
	character.move_intent = (direction.normalized() + aside).normalized()
	character.wants_roll = _step.get("roll", false)

	_stuck_time += delta
	if character.global_translation.distance_to(_last_position) > 0.5:
		_last_position = character.global_translation
		_stuck_time = 0.0
	elif _stuck_time > STUCK_SECONDS:
		_stuck_count += 1
		if _stuck_count >= 3:
			interrupt()
		else:
			character.jump()
			_begin_walk()


## Far from the camera: a few exact steps per second along the path. There is no
## collision here, so it must never leave the path.
func _walk_simplified(delta: float):
	_skipped += delta
	if _skipped < 0.2:
		return
	var speed = CountryballCharacter.ROLL_SPEED if _step.get("roll", false) and character.can_roll else CountryballCharacter.WALK_SPEED
	var left = speed * character.speed_scale * _skipped
	_skipped = 0.0
	var at = character.global_translation
	if not _path.empty() and manager.gate_ahead(at, _path[0]):
		return
	while left > 0.0 and not _path.empty():
		var distance = at.distance_to(_path[0])
		at = at.move_toward(_path[0], left)
		if distance <= left:
			_path.pop_front()
		left -= distance
	character.global_translation = at
	_last_position = at
	_stuck_time = 0.0
	if _path.empty():
		_next_step()


func _stop():
	character.move_intent = Vector3.ZERO
	character.wants_roll = false


func _label(size: int, color: Color, outline: Color, outline_size: int = 3):
	var label = Label3D.new()
	label.font = U.font(size, outline_size)
	label.modulate = color
	label.outline_modulate = outline
	label.pixel_size = 0.0075
	label.billboard = SpatialMaterial.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 2
	label.outline_render_priority = 1
	add_child(label)
	return label
