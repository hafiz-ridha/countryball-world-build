class_name TouchPad
extends Control
## For touch screens: a round stick on the left, big buttons on the right, and
## swiping anywhere else turns the camera. Several fingers work together. It
## presses the same actions as a controller does.

const REACH = 74.0
const BIG = 50.0
const BUTTONS = [["jump", "up", 0], ["interact", "hand", 1], ["roll", "spin", 2], ["zoom_in", "plus", 3], ["zoom_out", "minus", 4]]

var hud
# Kept here: a picture that is drawn has to stay in memory.
var _signs = []
var _stick_finger: int = -1
var _stick = Vector2.ZERO
var _look_finger: int = -1
## Finger to action.
var _held = {}


func _ready():
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for entry in BUTTONS:
		_signs.append(load("res://assets/icons/menu/t_%s.svg" % entry[1]))


func _base():
	return Vector2(118, 720 - (118 if not hud.world.building else hud._panel.rect_size.y + 110))


func _places():
	if hud.world.building:
		var y = 720 - hud._panel.rect_size.y - 60
		return [null, null, null, [Vector2(1220, y - 74), 32.0], [Vector2(1220, y), 32.0]]
	return [[Vector2(1190, 600), BIG], [Vector2(1066, 640), BIG], [Vector2(1190, 474), 42.0] if hud.world.player.can_roll else null,
			[Vector2(1090, 520), 30.0], [Vector2(1020, 556), 30.0]]


func _process(_delta):
	var on = GameInput.touching and hud.world._built and hud.overlay == null and not hud._menu.visible
	if visible and not on:
		_let_go()
	visible = on
	if on:
		update()


func _let_go():
	_stick_finger = -1
	_look_finger = -1
	_move(Vector2.ZERO)
	for finger in _held:
		Input.action_release(_held[finger])
	_held.clear()


func _move(to: Vector2):
	_stick = to
	for entry in [["move_left", -to.x], ["move_right", to.x], ["move_forward", -to.y], ["move_back", to.y]]:
		if entry[1] > 0.12:
			Input.action_press(entry[0], entry[1])
		else:
			Input.action_release(entry[0])


func _send(action: String, on: bool):
	var event = InputEventAction.new()
	event.action = action
	event.pressed = on
	Input.parse_input_event(event)


func _input(event):
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch(event.index, event.position)
		else:
			_lift(event.index)
	elif event is InputEventScreenDrag:
		if event.index == _stick_finger:
			_move(((event.position - _base()) / REACH).clamped(1.0))
		elif event.index == _look_finger:
			hud.world.camera_rig.turn(event.relative * 0.006)


func _touch(finger: int, at: Vector2):
	if at.distance_to(_base()) < REACH * 1.5:
		_stick_finger = finger
		_move(((at - _base()) / REACH).clamped(1.0))
		return
	var places = _places()
	for i in places.size():
		if places[i] != null and at.distance_to(places[i][0]) < places[i][1] + 10.0:
			_held[finger] = BUTTONS[i][0]
			_send(BUTTONS[i][0], true)
			return
	# In build mode a finger on the ground places things; the edges turn.
	if at.y > 80 and (at.y < 590 if not hud.world.building else at.x < 70 or at.x > 1130 and at.y < 300):
		_look_finger = finger


func _lift(finger: int):
	if finger == _stick_finger:
		_stick_finger = -1
		_move(Vector2.ZERO)
	if finger == _look_finger:
		_look_finger = -1
	if _held.has(finger):
		_send(_held[finger], false)
		_held.erase(finger)


## A finger here does not also click on the ground.
func covers(at: Vector2):
	if not visible:
		return false
	if at.distance_to(_base()) < REACH * 1.5 or at.x < 70 or at.x > 1130 and at.y < 300:
		return true
	for place in _places():
		if place != null and at.distance_to(place[0]) < place[1] + 10.0:
			return true
	return false


func _draw():
	var base = _base()
	draw_circle(base, REACH + 14, Color(1, 0.97, 0.9, 0.35))
	draw_arc(base, REACH + 14, 0, TAU, 40, Color(0.23, 0.18, 0.16, 0.45), 3.0, true)
	draw_circle(base + _stick * REACH * 0.7, 36, Color(1, 0.97, 0.9, 0.9))
	var places = _places()
	for i in places.size():
		if places[i] == null:
			continue
		var pressed = BUTTONS[i][0] in _held.values()
		draw_circle(places[i][0], places[i][1], Color(0.98, 0.84, 0.55, 0.95) if pressed else Color(1, 0.97, 0.9, 0.78))
		draw_arc(places[i][0], places[i][1], 0, TAU, 32, Color(0.23, 0.18, 0.16, 0.5), 3.0, true)
		var size = Vector2.ONE * places[i][1] * 1.05
		draw_texture_rect(_signs[i], Rect2(places[i][0] - size * 0.5, size), false)
