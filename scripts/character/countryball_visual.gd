class_name CountryballVisual
extends Spatial
## Look and animation of a Countryball: flag sphere, eyes, expressions, emotes.
## The origin sits on the ground below the ball. Forward is -Z.

signal emote_started(emote_name)

const RADIUS = 0.6
const EMOTE_SECONDS = {"greet": 1.8, "dance": 4.0, "sleep": INF, "happy": 2.5, "sad": 2.5, "eat": 8.0, "laugh": 3.0, "surprised": 2.2}

var emote = ""
## Never rolls or tilts, so the flag always stands the right way up.
var upright = false

var _emote_time: float = 0.0
var _hop_phase: float = 0.0
var _roll_angle: float = 0.0
var _squash: float = 0.0
var _squash_speed: float = 0.0
var _blink_in: float = 2.0
var _was_grounded = true

var _spin
var _head
var _accessories: Array = []
var _face
var _face_now = ""
var _eyes = "round"
var _brows = "none"
var _cheeks = "none"
var _body_material
var _sleep_label
func _init():
	_spin = Spatial.new()
	_spin.translation.y = RADIUS
	add_child(_spin)
	_head = Spatial.new()
	_head.translation.y = RADIUS
	add_child(_head)

	if St.countryball_visual__ball == null:
		var sphere = SphereMesh.new()
		sphere.radius = RADIUS
		sphere.height = RADIUS * 2.0
		sphere.radial_segments = 28
		sphere.rings = 14
		St.countryball_visual__ball = sphere
	_body_material = SpatialMaterial.new()
	_body_material.roughness = 0.65
	var ball = MeshInstance.new()
	ball.mesh = St.countryball_visual__ball
	ball.material_override = _body_material
	_spin.add_child(ball)
	_face = MeshInstance.new()
	_face.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_spin.add_child(_face)
	_sleep_label = Label3D.new()
	_sleep_label.text = "z Z z"
	_sleep_label.billboard = SpatialMaterial.BILLBOARD_ENABLED
	_sleep_label.pixel_size = 0.008
	_sleep_label.font = U.font(32, 3)
	_sleep_label.visible = false
	add_child(_sleep_label)
	_show_face("open")


func set_flag(texture):
	_body_material.albedo_texture = texture


## The names come from FaceLibrary.
func set_face(eyes: String, brows: String, cheeks: String):
	_eyes = eyes
	_brows = brows
	_cheeks = cheeks
	_face_now = ""
	_show_face("open")


## Entries look like {"type": "peci", "color": "#1d1d22"}.
func set_accessories(entries: Array):
	for old in _accessories:
		old.queue_free()
	_accessories.clear()
	for entry in AccessoryLibrary.shown(entries):
		var type: String = entry["type"]
		var node = MeshInstance.new()
		node.mesh = AccessoryLibrary.get_mesh(type, Color(entry["color"]))
		(_head if AccessoryLibrary.stays_up(type) else _spin).add_child(node)
		_accessories.append(node)


func play_emote(emote_name: String):
	if EMOTE_SECONDS.has(emote_name):
		emote = emote_name
		_emote_time = 0.0
		emit_signal("emote_started", emote_name)


## Eating, without the residents copying it.
func chew():
	emote = "eat"
	_emote_time = 0.0


func stop_emote():
	emote = ""


## Called every physics frame by the character body.
func animate(delta: float, speed: float, rolling: bool, grounded: bool):
	if speed > 0.4 or not grounded:
		stop_emote()
	_emote_time += delta
	if emote != "" and _emote_time > float(EMOTE_SECONDS[emote]):
		stop_emote()

	if grounded and not _was_grounded:
		_squash_speed = -4.5
	elif not grounded and _was_grounded:
		_squash_speed = 3.0
	_was_grounded = grounded

	var lift: float = 0.0
	var lean = Vector3.ZERO
	if rolling and speed > 0.4:
		_roll_angle = wrapf(_roll_angle - speed / RADIUS * delta, -PI, PI)
		_hop_phase = 0.0
	else:
		_roll_angle = lerp(_roll_angle, 0.0, 1.0 - exp(-10.0 * delta))
		if speed > 0.4 and grounded:
			_hop_phase += delta * (7.0 + speed)
			lift = abs(sin(_hop_phase)) * 0.22
			lean.z = sin(_hop_phase) * 0.12
		else:
			_hop_phase = 0.0
			lean.z = sin(Time.get_ticks_msec() * 0.0016) * 0.025

	var turn: float = 0.0
	match emote:
		"greet":
			lean.z = sin(_emote_time * 11.0) * 0.32
			lift = abs(sin(_emote_time * 5.5)) * 0.15
		"dance":
			lift = abs(sin(_emote_time * 7.0)) * 0.35
			lean.z = sin(_emote_time * 7.0) * 0.35
			turn = _emote_time * TAU * 0.5
		"happy":
			lift = abs(sin(_emote_time * 8.0)) * 0.45
		"sad":
			lean.x = -0.22
		"laugh":
			lift = abs(sin(_emote_time * 13.0)) * 0.13
			lean.x = 0.16 + sin(_emote_time * 13.0) * 0.06
		"surprised":
			# One start, then it stands and stares.
			lift = max(sin(min(_emote_time * 7.0, PI)), 0.0) * 0.6
			lean.x = 0.12
		"eat":
			lean.x = sin(_emote_time * 10.0) * 0.07
		"sleep":
			lean.z = 0.35
			lift = sin(_emote_time * 1.8) * 0.015

	if upright:
		lean = Vector3.ZERO

	# Spring-based squash and stretch.
	_squash_speed += (-_squash * 170.0 - _squash_speed * 14.0) * delta
	_squash = clamp(_squash + _squash_speed * delta, -0.3, 0.3)
	var breathe = sin(_emote_time * 1.8) * 0.03 if emote == "sleep" else 0.0
	var stretch = 1.0 + _squash + breathe
	scale = Vector3(1.0 / sqrt(stretch), stretch, 1.0 / sqrt(stretch))

	_spin.translation.y = RADIUS + max(lift, 0.0)
	_spin.rotation = Vector3(_roll_angle + lean.x, turn, lean.z)
	_head.translation = _spin.translation
	_head.rotation = Vector3(lean.x, turn, lean.z)
	_update_face(delta)


func _update_face(delta: float):
	_sleep_label.visible = emote == "sleep"
	_sleep_label.translation = Vector3(0.3, 1.5 + fmod(_emote_time, 2.0) * 0.2, 0.0)
	match emote:
		"greet", "dance", "happy":
			_show_face("happy")
		"sleep":
			_show_face("sleep")
		"sad":
			_show_face("sad")
		"laugh":
			_show_face("laugh")
		"surprised":
			_show_face("wow")
		"eat":
			_show_face("happy" if fmod(_emote_time, 0.5) < 0.25 else "open")
		_:
			_blink_in -= delta
			_show_face("sleep" if _blink_in < 0.0 else "open")
			if _blink_in < -0.12:
				_blink_in = rand_range(2.0, 5.0)


func _show_face(face: String):
	if face != _face_now:
		_face_now = face
		_face.mesh = FaceLibrary.mesh(_eyes, _brows, _cheeks, face)
