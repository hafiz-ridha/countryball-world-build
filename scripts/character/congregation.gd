class_name Congregation
extends Reference
## Praying together inside the mosque: the imam in front, straight rows behind,
## everyone just after the imam. Two rakaat, then a quiet moment. No sound is
## made and nothing is recited; the words below only name the movement.

## Far below the land, where nothing else is drawn.
const DEPTH = -200.0
const SPACE = 1.3
## The rows, by their distance from the middle of the hall.
const ROWS = [-3.2, -1.2]
const IN_ROW = 5
const LATE = 0.35
## Name, seconds, how far the ball leans forward (radians), how low it sits.
const STAND = ["Berdiri", 7.0, 0.0, 0.0]
const RAKAAT = [STAND, ["Rukuk", 3.4, 0.72, 0.06], ["Bangun dari rukuk", 2.2, 0.0, 0.0], ["Sujud", 3.6, 1.3, 0.2], ["Duduk di antara dua sujud", 2.6, 0.0, 0.2], ["Sujud", 3.6, 1.3, 0.2]]
const END = [["Duduk tahiyat", 6.0, 0.0, 0.2], ["Salam", 1.8, 0.0, 0.2, -1.0], ["Salam", 1.8, 0.0, 0.2, 1.0], ["Berdoa", 6.0, 0.1, 0.2]]

var world
var hall
var finished = false

var _steps = RAKAAT + RAKAAT + END
var _time: float = 0.0
var _balls: Array = []
var _poses: Array = []
var _seats: Array = []
var _shade
var _taken = {}
var _rain


## Free for the ball of a player: 0 is the middle of the last row, which is
## nearest to the eye.
func seat(number: int):
	return hall.global_transform.xform(Vector3([0.0, SPACE][number], 0, ROWS[-1]))


func open(new_world, object, own_seats: Array):
	world = new_world
	hall = Spatial.new()
	world.add_child(hall)
	hall.global_translation = Vector3(object.global_translation.x, DEPTH, object.global_translation.z)
	var room = MeshInstance.new()
	room.mesh = ModelLibrary.get_model("prayer_hall", Color.white).mesh
	room.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	var paint = ShaderMaterial.new()
	paint.shader = preload("res://scripts/architecture/indoors.shader")
	room.material_override = paint
	hall.add_child(room)
	# The balls are lit as outside, so at night they need a lamp.
	var lamp = OmniLight.new()
	lamp.translation = Vector3(0, 5.4, 1.0)
	lamp.omni_range = 16.0
	lamp.light_energy = 0.55
	lamp.light_color = Color("fff0cf")
	hall.add_child(lamp)
	var eye = Spatial.new()
	eye.translation = Vector3(0.0, 3.5, 5.6)
	eye.rotation.x = -0.23
	hall.add_child(eye)
	world.camera_rig.look_out_of(eye)
	# It does not rain in here.
	_rain = world.daylight.parts.get("hujan")
	if _rain != null and _rain.visible:
		_rain.visible = false
	else:
		_rain = null
	# The imam, then the rows from the middle outwards.
	_add_ball(Vector3(0, 0, -5.4), 0.0)
	var late = LATE
	for row in ROWS.size():
		for i in IN_ROW:
			var place = (i + 1) / 2 * (1 if i % 2 == 1 else -1)
			var number = i if row == ROWS.size() - 1 and i < 2 else -1
			if number in own_seats:
				continue
			var ball = _add_ball(Vector3(place * SPACE, 0, ROWS[row]), late + 0.04 * (_balls.size() % 4))
			if number >= 0:
				_taken[number] = ball
	_shade = CanvasLayer.new()
	_shade.layer = 3
	var dark = ColorRect.new()
	dark.color = Color(0.06, 0.05, 0.04)
	dark.set_anchors_preset(Control.PRESET_WIDE)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.add_child(dark)
	world.add_child(_shade)


func _add_ball(at: Vector3, late: float):
	var ball = CountryballVisual.new()
	hall.add_child(ball)
	ball.translation = at
	ball.set_flag(load(world.config["flag"]))
	ball.upright = not world.player.can_roll
	var brains = world.npcs.brains
	if not brains.empty():
		var profile = brains[_balls.size() % brains.size()].profile
		ball.set_face(profile.get("eyes", "round"), profile.get("brows", "none"), profile.get("cheeks", "none"))
	var cap = "peci" if world.config["id"] in ["ID", "MY", "SG", "TH"] else "taqiyah"
	ball.set_accessories([{"type": cap, "color": ["#f4f1ea", "#1d1d22", "#f4f1ea", "#2f5f4f"][_balls.size() % 4]}])
	_balls.append(ball)
	_poses.append(Vector3.ZERO)
	_seats.append(late)
	return ball


## The place of a friend from the other Switch, who brings their own ball.
func leave_free(number: int, on: bool):
	if _taken.has(number):
		_taken[number].visible = not on


## Which movement it is at this time, or null after the last one.
func _step_at(time: float):
	for entry in _steps:
		if time < entry[1]:
			return entry
		time -= entry[1]
	return null


func words():
	var entry = _step_at(_time)
	return entry[0] if entry != null else END[-1][0]


func step(delta: float, own: Array):
	_time += delta
	if _shade != null:
		var dark = 1.0 - _time * 1.6
		_shade.get_child(0).color.a = clamp(dark, 0.0, 1.0)
		if dark <= 0.0:
			_shade.queue_free()
			_shade = null
	for i in _balls.size():
		_poses[i] = _pose(_balls[i], _poses[i], _time - _seats[i], delta)
	for one in own:
		one["pose"] = _pose(one["visual"], one["pose"], _time - LATE, delta)
	finished = _step_at(_time) == null


## Leans, sits and turns one ball a little further towards what it should do.
## The ball that may never tip stays upright and only bends down.
func _pose(ball, now: Vector3, time: float, delta: float):
	var entry = _step_at(max(time, 0.0))
	var goal = Vector3.ZERO
	if entry == null:
		goal = Vector3(0, END[-1][3], 0)
	else:
		goal = Vector3(entry[2], entry[3], entry[4] if entry.size() > 4 else 0.0)
	now = now.linear_interpolate(goal, 1.0 - exp(-3.6 * delta))
	ball.stop_emote()
	ball.rotation.y = -now.z * 0.75
	ball.animate(max(delta, 0.0001), 0.0, false, true)
	var low = now.y + (now.x * 0.22 if ball.upright else 0.0)
	if not ball.upright:
		ball._spin.rotation = Vector3(-now.x, 0, 0)
		ball._head.rotation = ball._spin.rotation
	ball.scale = Vector3(1.0 + low * 0.35, 1.0 - low, 1.0 + low * 0.35)
	return now


func close():
	if is_instance_valid(world.camera_rig):
		world.camera_rig.look_out_of(null)
	if _shade != null:
		_shade.queue_free()
		_shade = null
	if _rain != null and is_instance_valid(_rain):
		_rain.visible = true
	_rain = null
	if is_instance_valid(hall):
		hall.queue_free()
	_balls = []
	_taken = {}
