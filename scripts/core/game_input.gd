extends Node
## Input adapter. Gameplay reads actions and vectors from here only, so another
## platform can replace this file without touching gameplay code.

signal device_changed(using_gamepad)
signal second_joined
signal second_left
## The controller of the first player went away.
signal first_left

## Button labels. Actions below are written with Xbox labels; on a Nintendo
## controller A and B, and X and Y, sit in each other's place, and the action
## follows the label.
enum Layout { AUTO, XBOX, SWITCH }

const DEADZONE = 0.2
## Order of the pictures in assets/fonts/buttons.ttf, from character 0xE100 on.
const PICTURES = ["A", "B", "X", "Y", "LB", "RB", "LT", "RT", "Start", "Back", "LS", "RS", "L3", "R3", "Pad", "Up", "Down", "Left", "Right"]
const WORDS = {"LS": "Stik kiri", "RS": "Stik kanan", "L3": "Tekan stik kiri", "R3": "Tekan stik kanan", "Pad": "D-pad",
		"Up": "D-pad atas", "Down": "D-pad bawah", "Left": "D-pad kiri", "Right": "D-pad kanan"}

## Actions that the player may put on another key or button, with their words.
## The keys and buttons 1-9, Escape, Start and Y have a fixed place.
const REMAP = [["jump", "Lompat"], ["roll", "Gelinding"], ["interact", "Pakai, sapa, makan"], ["bag", "Tas"], ["hotbar_prev", "Hotbar: sebelumnya"], ["hotbar_next", "Hotbar: berikutnya"],
		["map", "Peta"], ["build_toggle", "Mode bangun"], ["zoom_in", "Kamera mendekat"], ["zoom_out", "Kamera menjauh"], ["emote_greet", "Emote: sapa"], ["emote_dance", "Emote: menari"],
		["emote_happy", "Emote: senang"], ["emote_sad", "Emote: sedih"], ["emote_sleep", "Emote: tidur"], ["move_forward", "Maju"], ["move_back", "Mundur"], ["move_left", "Kiri"], ["move_right", "Kanan"]]
const KEYS_ONLY = ["build_toggle", "move_forward", "move_back", "move_left", "move_right"]
const TOKENS = {"Jump": "jump", "Roll": "roll", "Use": "interact", "Bag": "bag", "Prev": "hotbar_prev", "Next": "hotbar_next", "Build": "build_toggle", "ZoomIn": "zoom_in", "ZoomOut": "zoom_out"}
const PAD_NAMES = {JOY_XBOX_A: "A", JOY_XBOX_B: "B", JOY_XBOX_X: "X", JOY_XBOX_Y: "Y", JOY_L: "LB", JOY_R: "RB", JOY_L2: "LT", JOY_R2: "RT", JOY_L3: "L3", JOY_R3: "R3", JOY_SELECT: "Back",
		JOY_START: "Start", JOY_DPAD_UP: "Up", JOY_DPAD_DOWN: "Down", JOY_DPAD_LEFT: "Left", JOY_DPAD_RIGHT: "Right"}

const WAYS = ["ui_left", "ui_right", "ui_up", "ui_down"]
const WALK_AFTER = 0.42
const WALK_EVERY = 0.12

var using_gamepad = false
## How long each way has been held, and something that can ask for the focus.
var _walking = {}
var _eye
## A finger was the last to do something; never on the console, which always has
## its controller.
var touching = false
## What the player put elsewhere: action to key, action to button as labelled.
var own_keys = {}
var own_pads = {}
## True after a touch or mouse event: aim there, not at the screen centre.
var pointing = false
var layout = Layout.AUTO
## Whether the labels of a Nintendo controller are in use now.
var nintendo = false

## The controller of the second player, -1 when there is none.
var second: int = -1
## Someone may join by pressing a button on another controller.
var waiting = false

var _device: int = 0
## Whose buttons the actions below listen to; -1 is any controller.
var _only: int = -1
var _repeat = {}
## Hints that were worked out already; empty again when a button moves.
var _hints = {}
var _order: int = 0


func _enter_tree():
	pause_mode = Node.PAUSE_MODE_PROCESS
	using_gamepad = is_console()
	randomize()
	Input.connect("joy_connection_changed", self, "_fn_game_input0")
	_map_actions()


func _ready():
	call_deferred("_read_settings")


func _read_settings():
	use_settings()
	UiTheme.use_settings()
	Lang.use()
	set_layout(-1)


## Chooses the button labels; -1 reads the saved choice.
func set_layout(value: int):
	if value < 0:
		var saved = SaveManager.load_settings().get("controller")
		value = int(saved) if typeof(saved) == TYPE_REAL or typeof(saved) == TYPE_INT else 0
	else:
		SaveManager.set_setting("controller", value)
	layout = Layout.SWITCH if is_console() else U.clampi(value, 0, 2)
	_update_layout()


## What is printed on the button with this Xbox label.
func label(button: String):
	if nintendo:
		return {"LB": "L", "RB": "R", "LT": "ZL", "RT": "ZR", "Start": "+"}.get(button, button)
	return button


## The button as a picture on a Nintendo controller, otherwise its name.
func sign_of(button: String):
	if nintendo:
		return char(0xE100 + PICTURES.find(button))
	return WORDS.get(button, button)


## Fills the {A}, {LS}, ... in a text with the buttons of the controller in use.
func hint(text: String):
	# Asked for in every frame, while the answer changes only with the buttons.
	var key = "%s|%d%d%d%s" % [text, int(using_gamepad), int(nintendo), layout, TranslationServer.get_locale()]
	if _hints.has(key):
		return _hints[key]
	if _hints.size() > 200:
		_hints.clear()
	_hints[key] = _hint_now(text)
	return _hints[key]


func _hint_now(text: String):
	text = U.t(text)
	for token in TOKENS:
		if ("{%s}" % token) in text:
			text = text.replace("{%s}" % token, sign_of(pad_of(TOKENS[token])) if using_gamepad or token in ["Jump", "Roll", "Use"] and "{LS}" in text else key_of(TOKENS[token]))
	for button in PICTURES:
		text = text.replace("{%s}" % button, sign_of(button))
	return text


## The words on the key of this action.
func key_of(action: String):
	for event in InputMap.get_action_list(action):
		if event is InputEventKey:
			return {"Space": "Spasi", "BraceLeft": "[", "BraceRight": "]", "Equal": "+", "Minus": "-", "Escape": "Esc"}.get(OS.get_scancode_string(event.physical_scancode), OS.get_scancode_string(event.physical_scancode))
	return ""


## The label of the button of this action.
func pad_of(action: String):
	for event in InputMap.get_action_list(action):
		if event is InputEventJoypadButton:
			return PAD_NAMES.get(_placed(event.button_index), "?")
	return ""


## Puts an action on another key or button. Whatever was there takes the old
## place, so nothing gets lost. Returns what is wrong, or nothing.
func remap(action: String, event):
	var key = event is InputEventKey
	var now = {}
	for entry in REMAP:
		for one in InputMap.get_action_list(entry[0]):
			if key and one is InputEventKey:
				now[entry[0]] = one.physical_scancode
				break
			if not key and one is InputEventJoypadButton and not (entry[0] in KEYS_ONLY):
				now[entry[0]] = _placed(one.button_index)
				break
	var wanted = (event.physical_scancode if event.physical_scancode != 0 else event.scancode) if key else _placed(event.button_index)
	if key and (wanted == KEY_ESCAPE or wanted >= KEY_1 and wanted <= KEY_9) or not key and (wanted in [JOY_START, JOY_XBOX_Y] or action in KEYS_ONLY or not PAD_NAMES.has(wanted)):
		return "Tombol itu tempatnya tetap."
	var own = own_keys if key else own_pads
	for other in now:
		if now[other] == wanted and other != action:
			own[other] = now[action]
	own[action] = wanted
	_keep_own()
	return ""


func forget_remaps():
	own_keys = {}
	own_pads = {}
	_keep_own()


func _keep_own():
	SaveManager.set_setting("own_keys", own_keys)
	SaveManager.set_setting("own_pads", own_pads)
	_map_actions()
	emit_signal("device_changed", using_gamepad)


func _read_own(kind: String):
	var result = {}
	var saved = SaveManager.load_settings().get(kind)
	if typeof(saved) == TYPE_DICTIONARY:
		for entry in REMAP:
			var value = saved.get(entry[0])
			if typeof(value) == TYPE_REAL or typeof(value) == TYPE_INT:
				if kind == "own_keys" and value > 0 or kind == "own_pads" and PAD_NAMES.has(int(value)) and not (entry[0] in KEYS_ONLY):
					result[entry[0]] = int(value)
	return result


## The label of the button for jumping, rolling or using; the player may let
## two of them change places.
func button_of(action: String):
	return {"Jump": ["A", "B", "X"], "Roll": ["X", "X", "A"], "Use": ["B", "A", "B"]}[action][_order]


func use_settings():
	var saved = SaveManager.load_settings().get("buttons", 0)
	_order = U.clampi(int(saved), 0, 2) if typeof(saved) == TYPE_REAL or typeof(saved) == TYPE_INT else 0
	own_keys = _read_own("own_keys")
	own_pads = _read_own("own_pads")
	_map_actions()


func _pad(action: String):
	return {"A": JOY_XBOX_A, "B": JOY_XBOX_B, "X": JOY_XBOX_X}[button_of(action)]


## True for Nintendo's own controllers and those that copy their labels.
static func is_nintendo(joy_name: String, guid = ""):
	var lower = joy_name.to_lower()
	# A USB vendor id sits in bytes 4 and 5 of the GUID, low byte first.
	return guid.substr(8, 4).to_lower() == "7e05" or "057e" in lower \
			or U.any(["nintendo", "switch", "joy-con", "joycon"], Cb.new(load("res://scripts/core/game_input.gd"), "_fn_game_input1", [lower]))


## Gives the actions that end in _2 to this controller; -1 ends playing together.
func set_second(device: int):
	second = device
	_only = _device if device >= 0 else -1
	waiting = false
	_map_actions()


## The two controllers change places; the first set of actions is the one that
## can build and open the menu.
func swap():
	if second < 0:
		return
	var kept = _device
	_device = second
	second = kept
	_only = _device
	_map_actions()


func _update_layout():
	var now = layout == Layout.SWITCH
	if layout == Layout.AUTO:
		var pads = Input.get_connected_joypads()
		var pad = _device if _device in pads else (pads[0] if not pads.empty() else -1)
		now = is_console() or pad >= 0 and is_nintendo(_joy_name(pad), Input.get_joy_guid(pad))
	if now != nintendo:
		nintendo = now
		_map_actions()
	emit_signal("device_changed", using_gamepad)


## The Nintendo Switch: its controllers have their own labels and there is no
## keyboard or mouse, only a touch screen that acts as a mouse.
static func is_console():
	return OS.get_name() == "Switch" or OS.has_environment("AS_CONSOLE")


func _joy_name(pad: int):
	return Input.get_joy_name(pad)


## Position of the button with this label on the controller in use.
func _placed(button):
	if nintendo:
		match button:
			JOY_XBOX_A: return JOY_XBOX_B
			JOY_XBOX_B: return JOY_XBOX_A
			JOY_XBOX_X: return JOY_XBOX_Y
			JOY_XBOX_Y: return JOY_XBOX_X
	return button


func _map_actions():
	if second >= 0:
		var first = _only
		_only = second
		for entry in [["move_left", JOY_ANALOG_LX, -1.0], ["move_right", JOY_ANALOG_LX, 1.0], ["move_forward", JOY_ANALOG_LY, -1.0], ["move_back", JOY_ANALOG_LY, 1.0]]:
			_action(entry[0] + "_2", [], [], [[entry[1], entry[2]]])
		for entry in [["jump", _pad("Jump")], ["roll", _pad("Roll")], ["interact", _pad("Use")], ["emote_greet", JOY_DPAD_UP], ["emote_dance", JOY_DPAD_RIGHT],
				["emote_sleep", JOY_DPAD_DOWN], ["emote_happy", JOY_DPAD_LEFT], ["emote_sad", JOY_L3], ["hotbar_prev", JOY_L], ["hotbar_next", JOY_R], ["bag", JOY_SELECT], ["zoom_in", JOY_R2], ["zoom_out", JOY_L2], ["build_toggle", JOY_XBOX_Y]]:
			_action(entry[0] + "_2", [], [entry[1]], [])
		_only = first
	_map_menu("ui_accept", JOY_XBOX_A)
	_map_menu("ui_cancel", JOY_XBOX_B)
	for entry in [["ui_left", JOY_ANALOG_LX, -1.0], ["ui_right", JOY_ANALOG_LX, 1.0], ["ui_up", JOY_ANALOG_LY, -1.0], ["ui_down", JOY_ANALOG_LY, 1.0]]:
		var stick = InputEventJoypadMotion.new()
		stick.axis = entry[1]
		stick.axis_value = entry[2]
		stick.device = -1
		if not InputMap.action_has_event(entry[0], stick):
			InputMap.action_add_event(entry[0], stick)
	_action("move_left", [KEY_A, KEY_LEFT], [], [[JOY_ANALOG_LX, -1.0]])
	_action("move_right", [KEY_D, KEY_RIGHT], [], [[JOY_ANALOG_LX, 1.0]])
	_action("move_forward", [KEY_W, KEY_UP], [], [[JOY_ANALOG_LY, -1.0]])
	_action("move_back", [KEY_S, KEY_DOWN], [], [[JOY_ANALOG_LY, 1.0]])
	_action("look_left", [KEY_Q], [], [[JOY_ANALOG_RX, -1.0]])
	_action("look_right", [KEY_E], [], [[JOY_ANALOG_RX, 1.0]])
	_action("look_up", [], [], [[JOY_ANALOG_RY, -1.0]])
	_action("look_down", [], [], [[JOY_ANALOG_RY, 1.0]])
	_action("jump", [KEY_SPACE], [_pad("Jump")])
	_action("roll", [KEY_SHIFT], [_pad("Roll")])
	_action("emote_greet", [KEY_H], [JOY_DPAD_UP])
	_action("emote_dance", [KEY_J], [JOY_DPAD_RIGHT])
	_action("emote_sleep", [KEY_K], [JOY_DPAD_DOWN])
	_action("emote_happy", [KEY_L], [JOY_DPAD_LEFT])
	_action("emote_sad", [KEY_N], [JOY_L3])
	for i in 9:
		_action("slot_%d" % (i + 1), [KEY_1 + i], [])
	_action("hotbar_prev", [KEY_BRACELEFT], [JOY_L])
	_action("hotbar_next", [KEY_BRACERIGHT], [JOY_R])
	_action("bag", [KEY_I], [JOY_SELECT])
	_action("map", [KEY_M], [JOY_R3])
	_action("interact", [KEY_F], [_pad("Use")])
	_action("pause", [KEY_ESCAPE], [JOY_START])
	_action("zoom_in", [KEY_EQUAL, KEY_KP_ADD], [JOY_R2], [[JOY_ANALOG_R2, 1.0]])
	_action("zoom_out", [KEY_MINUS, KEY_KP_SUBTRACT], [JOY_L2], [[JOY_ANALOG_L2, 1.0]])
	_action("build_toggle", [KEY_B], [JOY_XBOX_Y])
	_action("build_confirm", [KEY_ENTER], [JOY_XBOX_A])
	_action("build_cancel", [], [JOY_XBOX_B])
	_action("build_rotate", [KEY_R], [JOY_XBOX_X])
	# On a controller the confirm button picks up what is already selected.
	_action("build_move", [KEY_M], [])
	_action("build_duplicate", [KEY_F], [JOY_DPAD_UP])
	_action("build_delete", [KEY_X, KEY_DELETE], [JOY_SELECT])
	_action("build_color", [KEY_C], [JOY_R3])
	_action("build_grid", [KEY_G], [JOY_L3])
	_action("build_fold", [KEY_V], [JOY_DPAD_DOWN])
	_action("build_erase", [KEY_T], [])
	_action("build_undo", [KEY_Z], [JOY_L2], [[JOY_ANALOG_L2, 1.0]])
	_action("build_redo", [KEY_Y], [JOY_R2], [[JOY_ANALOG_R2, 1.0]])
	_action("build_prev_item", [KEY_COMMA], [JOY_DPAD_LEFT])
	_action("build_next_item", [KEY_PERIOD], [JOY_DPAD_RIGHT])
	_action("build_prev_category", [KEY_PAGEUP], [JOY_L, JOY_DPAD_UP])
	_action("build_next_category", [KEY_TAB, KEY_PAGEDOWN], [JOY_R])
	_action("menu_prev", [KEY_PAGEUP], [JOY_L])
	_action("menu_next", [KEY_PAGEDOWN], [JOY_R])
	_action("menu_delete", [KEY_DELETE], [JOY_XBOX_X])
	_action("menu_more", [KEY_M], [JOY_XBOX_Y])
	_action("menu_cook", [], [JOY_R2], [[JOY_ANALOG_R2, 1.0]])
	_action("menu_filter", [], [JOY_L2], [[JOY_ANALOG_L2, 1.0]])
	_action("photo_filter", [KEY_TAB], [JOY_R])
	_action("photo_face", [KEY_V], [JOY_SELECT])


func move_vector(suffix = ""):
	if suffix != "" and second < 0:
		return Vector2.ZERO
	return _vector("move_left" + suffix, "move_right" + suffix, "move_forward" + suffix, "move_back" + suffix)


## True when the button goes down and again and again while it is held. Read from
## the state of the button, so no other node can keep the press from arriving.
func repeats(action: String, delta: float):
	if not Input.is_action_pressed(action):
		_repeat.erase(action)
		return false
	if not _repeat.has(action):
		_repeat[action] = 0.45
		return true
	_repeat[action] -= delta
	if _repeat[action] > 0.0:
		return false
	_repeat[action] = 0.16
	return true


## Holding the D-pad or the stick walks on through a menu; the engine itself
## only repeats keys.
func _process(delta: float):
	if not using_gamepad:
		return
	for way in WAYS:
		if not Input.is_action_pressed(way):
			_walking.erase(way)
			continue
		_walking[way] = _walking.get(way, 0.0) + delta
		if _walking[way] > WALK_AFTER:
			_walking[way] -= WALK_EVERY
			if _eye == null:
				_eye = Control.new()
				_eye.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(_eye)
			if _eye.get_focus_owner() != null:
				var step = InputEventAction.new()
				step.action = way
				step.pressed = true
				Input.parse_input_event(step)


## Forgets held buttons: they count again only after a new press.
func hold_off(actions: Array):
	for action in actions:
		if Input.is_action_pressed(action):
			_repeat[action] = 1.0e9


func look_vector():
	return _vector("look_left", "look_right", "look_up", "look_down")


## Like Input.get_vector(), which ignores actions pressed by code.
func _vector(left: String, right: String, up: String, down: String):
	var result = Input.get_vector(left, right, up, down)
	if result == Vector2.ZERO:
		result = Vector2(Input.get_action_strength(right) - Input.get_action_strength(left), Input.get_action_strength(down) - Input.get_action_strength(up))
	return result.normalized() if result.length_squared() > 1.0 else result


## Menus of the engine keep their keys and only move the controller button.
func _map_menu(action: String, button):
	_hints.clear()
	for event in InputMap.get_action_list(action):
		if event is InputEventJoypadButton:
			InputMap.action_erase_event(action, event)
	var event = InputEventJoypadButton.new()
	event.button_index = _placed(button)
	event.device = _only
	InputMap.action_add_event(action, event)


func _input(event):
	if event is InputEventScreenTouch and not is_console() and SaveManager.load_settings().get("touch", true) == true:
		touching = true
		emit_signal("device_changed", using_gamepad)
	elif touching and (event is InputEventKey or event is InputEventJoypadButton):
		touching = false
		emit_signal("device_changed", using_gamepad)
	if waiting and event is InputEventJoypadButton and event.pressed and event.device != _device:
		set_second(event.device)
		get_tree().set_input_as_handled()
		emit_signal("second_joined")
		return
	if second >= 0 and (event is InputEventJoypadButton or event is InputEventJoypadMotion) and event.device == second:
		return
	if (event is InputEventJoypadButton or event is InputEventJoypadMotion and abs((event).axis_value) > 0.5) \
			and event.device != _device:
		_device = event.device
		_update_layout()
	var gamepad = using_gamepad
	if event is InputEventJoypadButton:
		gamepad = true
	elif event is InputEventJoypadMotion:
		if abs((event).axis_value) > 0.5:
			gamepad = true
	elif event is InputEventKey or event is InputEventMouse:
		gamepad = is_console()
		pointing = true
	if event is InputEventJoypadButton or event is InputEventJoypadMotion and gamepad and abs(event.axis_value) > 0.5:
		pointing = false
	if gamepad != using_gamepad:
		using_gamepad = gamepad
		emit_signal("device_changed", gamepad)


func _action(action: String, keys: Array, buttons: Array, axes: Array = []):
	_hints.clear()
	var plain = action.trim_suffix("_2")
	if own_keys.has(plain) and not keys.empty():
		keys = [own_keys[plain]]
	if own_pads.has(plain) and not buttons.empty():
		buttons = [own_pads[plain]]
		axes = []
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action, DEADZONE if not axes.empty() else 0.5)
	for key in keys:
		var key_event = InputEventKey.new()
		key_event.physical_scancode = key
		InputMap.action_add_event(action, key_event)
	for button in buttons:
		var button_event = InputEventJoypadButton.new()
		button_event.button_index = _placed(button)
		button_event.device = _only
		InputMap.action_add_event(action, button_event)
	for axis in axes:
		var axis_event = InputEventJoypadMotion.new()
		axis_event.axis = axis[0]
		axis_event.axis_value = axis[1]
		axis_event.device = _only
		InputMap.action_add_event(action, axis_event)


func _fn_game_input0(id: int, on):
	if not on and id == second:
		set_second(-1)
		emit_signal("second_left")
	elif not on and id == _device and using_gamepad:
		emit_signal("first_left")
	_update_layout()


static func _fn_game_input1(word, lower):
	return word in lower
