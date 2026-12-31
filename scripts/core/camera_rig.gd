class_name CameraRig
extends Spatial
## Orbit camera. Follows a target, or pans freely while building.

const MIN_PITCH = deg2rad(-80.0)
const MAX_PITCH = deg2rad(-6.0)
const PAN_SPEED = 14.0
const PHOTO_REACH = 30.0
const PHOTO_MAX_PITCH = deg2rad(50.0)

var target
var free_mode = false
## Photo mode: the camera leaves the player, but not by more than this.
var photo_mode = false
var pan_bounds = Rect2(-40, -30, 80, 60)
var yaw: float = 0.0
var pitch = deg2rad(-20.0)
var distance: float = 8.0
## Moves the picture sideways, for a panel that covers one half.
var aside: float = 0.0
## Photo mode: how far the picture leans, in degrees.
var tilt: float = 0.0
## At least this far away, so that two players fit in.
## The same buttons are the pedals now.
var driving = false
var least_distance: float = 0.0
## Settings of the player: how fast it turns, and which way.
var sensitivity: float = 1.0
var inverted = false
## Less motion: the camera keeps to its place instead of gliding.
var calm = false
## Looks this much higher, for a kite in the air.
var lift: float = 0.0

## A cabin to look out of, instead of following the target.
var cab
var _cab_look = Vector2.ZERO
var _cab_hands: Array = []

var _dragging = false
var _explore_view = Vector2(deg2rad(-20.0), 8.0)

onready var _arm = $Arm
onready var camera = $Arm/Camera


func _ready():
	read_settings()
	_apply(1.0)


func read_settings():
	var saved = SaveManager.load_settings()
	var speed = saved.get("camera_speed", 1.0)
	sensitivity = clamp(float(speed), 0.3, 2.0) if typeof(speed) == TYPE_REAL or typeof(speed) == TYPE_INT else 1.0
	inverted = saved.get("camera_inverted", false) == true
	calm = saved.get("calm", false) == true


func set_free_mode(on: bool):
	if on == free_mode:
		return
	free_mode = on
	if on:
		_explore_view = Vector2(pitch, distance)
		pitch = deg2rad(-48.0)
		distance = 24.0
		_arm.collision_mask = 0
	else:
		pitch = _explore_view.x
		distance = _explore_view.y
		_arm.collision_mask = 1


func set_photo_mode(on: bool):
	photo_mode = on
	if not on:
		pitch = clamp(pitch, MIN_PITCH, MAX_PITCH)
		distance = clamp(distance, 4.0, 22.0)


## Dashboard and window frame, with a needle for the speed and one for the height.
func make_cab(model: String):
	var node = Spatial.new()
	var frame = MeshInstance.new()
	frame.mesh = ModelLibrary.get_model(model, Color("3a4250")).mesh
	frame.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	node.add_child(frame)
	_cab_hands = []
	for x in [-0.2, 0.2]:
		var hand = MeshInstance.new()
		hand.mesh = ModelLibrary.get_model("cabin_needle", Color("ff5a4a")).mesh
		hand.translation = Vector3(x, -0.3, -0.72)
		hand.rotation.x = -0.5
		hand.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		node.add_child(hand)
		_cab_hands.append(hand)
	return node


## The two needles, 0 to 1 each.
func show_speed(first: float, second: float):
	for i in _cab_hands.size():
		if is_instance_valid(_cab_hands[i]):
			_cab_hands[i].rotation.z = lerp(2.1, -2.1, clamp([first, second][i], 0.0, 1.0))


## Looks out of this cabin; null goes back to following the target.
func look_out_of(new_cab):
	cab = new_cab
	_cab_look = Vector2.ZERO
	camera.near = 0.05 if cab != null else 0.15
	if cab == null:
		_cab_hands = []
		rotation = Vector3(0, yaw, 0)
		if target != null:
			global_translation = _target_point()
		_apply(1.0)


func _ride_along(delta: float):
	var look = GameInput.look_vector() * delta * 2.0 * sensitivity
	if inverted:
		look.y = -look.y
	_cab_look.x = clamp(_cab_look.x - look.x, -2.2, 2.2)
	_cab_look.y = clamp(_cab_look.y - look.y, -0.7, 0.6)
	if look == Vector2.ZERO and not _dragging:
		_cab_look *= exp(-1.2 * delta)
	global_transform = cab.global_transform.orthonormalized()
	yaw = global_transform.basis.get_euler().y
	_arm.rotation = Vector3(_cab_look.y, _cab_look.x, 0)
	_arm.spring_length = 0.0
	camera.h_offset = 0.0
	camera.rotation.z = 0.0


func to_world_direction(input: Vector2):
	# Written out: see CountryballCharacter about methods on a console.
	var c = cos(yaw)
	var s = sin(yaw)
	return Vector3(input.x * c + input.y * s, 0.0, input.y * c - input.x * s)


func snap_to_target():
	if target != null:
		global_translation = _target_point()
	_apply(1.0)


func _unhandled_input(event):
	if event is InputEventMouseButton:
		var button = event
		match button.button_index:
			BUTTON_RIGHT:
				_dragging = button.pressed
			BUTTON_LEFT:
				if not free_mode:
					_dragging = button.pressed
			BUTTON_WHEEL_UP:
				_zoom(0.9)
			BUTTON_WHEEL_DOWN:
				_zoom(1.1)
	elif event is InputEventMouseMotion and _dragging:
		var motion = (event).relative * 0.005
		if cab != null:
			_cab_look = Vector2(clamp(_cab_look.x - motion.x, -2.2, 2.2), clamp(_cab_look.y - motion.y, -0.7, 0.6))
			return
		yaw -= motion.x
		pitch = clamp(pitch - motion.y, MIN_PITCH, _max_pitch())


## Turns by a finger or a mouse.
func turn(motion: Vector2):
	yaw -= motion.x * sensitivity
	pitch = clamp(pitch - motion.y * sensitivity * (-1.0 if inverted else 1.0), MIN_PITCH, _max_pitch())


func _notification(what: int):
	if what == NOTIFICATION_WM_FOCUS_OUT:
		_dragging = false


func _process(delta: float):
	# A release over the UI never reaches _unhandled_input.
	if _dragging and Input.get_mouse_button_mask() == 0:
		_dragging = false
	if cab != null and is_instance_valid(cab):
		_ride_along(delta)
		return
	var look = GameInput.look_vector() * delta * 2.4 * sensitivity
	if inverted:
		look.y = -look.y
	yaw -= look.x
	# While building, the triggers undo and redo instead.
	var zoom = Input.get_action_strength("zoom_out") - Input.get_action_strength("zoom_in")
	if zoom != 0.0 and not free_mode and not driving:
		_zoom(1.0 + zoom * delta * 1.5)
	pitch = clamp(pitch - look.y, MIN_PITCH, _max_pitch())
	if photo_mode:
		var move = to_world_direction(GameInput.move_vector()) * PAN_SPEED * 0.6 * delta
		move.y = (Input.get_action_strength("jump") - Input.get_action_strength("roll")) * PAN_SPEED * 0.4 * delta
		var middle = _target_point()
		var away = global_translation + move - middle
		if away.length() > PHOTO_REACH:
			away = away.normalized() * PHOTO_REACH
		var p = middle + away
		p.y = max(p.y, 0.4)
		global_translation = p
	elif free_mode:
		var move = to_world_direction(GameInput.move_vector()) * PAN_SPEED * delta * (distance / 24.0)
		var p = global_translation + move
		p.x = clamp(p.x, pan_bounds.position.x, pan_bounds.end.x)
		p.z = clamp(p.z, pan_bounds.position.y, pan_bounds.end.y)
		p.y = lerp(p.y, 0.0, 1.0 - exp(-6.0 * delta))
		global_translation = p
	elif target != null:
		global_translation = global_translation.linear_interpolate(_target_point(), 1.0 - exp(-14.0 * delta))
	_apply(1.0 if calm else 1.0 - exp(-12.0 * delta))


func _max_pitch():
	return PHOTO_MAX_PITCH if photo_mode else MAX_PITCH


func _zoom(factor: float):
	if photo_mode:
		distance = clamp(distance * factor, 1.6, 30.0)
		return
	distance = clamp(distance * factor, 8.0 if free_mode else 4.0, 50.0 if free_mode else 22.0)


func _target_point():
	var at = target.global_translation + Vector3.UP * (1.1 + lift)
	# It stays above when someone drops off the edge of the world.
	at.y = max(at.y, -1.4)
	return at


func _apply(weight: float):
	rotation.y = lerp_angle(rotation.y, yaw, weight)
	_arm.rotation.y = 0.0
	_arm.rotation.x = lerp(_arm.rotation.x, pitch, weight)
	_arm.spring_length = lerp(_arm.spring_length, distance if free_mode or photo_mode else max(distance, least_distance), weight)
	camera.rotation.z = deg2rad(tilt)
	camera.h_offset = lerp(camera.h_offset, -aside, weight)
