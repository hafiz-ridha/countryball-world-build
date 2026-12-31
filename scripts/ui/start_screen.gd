class_name StartScreen
extends Control
## The cover picture, as the boot splash shows it, with a button that breathes.
## A tap, a click, any key or any button of a controller opens the main menu.

signal started

const PICTURE = preload("res://assets/branding/splash.png")
const NAVY = Color("12347c")
const GOLD = Color("ffc21c")
## Middle of the button, as a part of the picture.
const AT = Vector2(0.522, 0.911)
## So that the press that started the game is not taken for an answer.
const REST = 0.35

var leaving = false

var _pill
var _words
var _age: float = 0.0
var _gone: float = 0.0


func _ready():
	theme = UiTheme.create()
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var picture = TextureRect.new()
	picture.texture = PICTURE
	picture.expand = true
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.show_behind_parent = true
	picture.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	add_child(picture)
	_pill = PanelContainer.new()
	var box = StyleBoxFlat.new()
	box.bg_color = NAVY
	box.border_color = Color.white
	box.set_border_width_all(5)
	box.set_corner_radius_all(36)
	box.shadow_color = Color(0.04, 0.12, 0.05, 0.35)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 5)
	box.content_margin_left = 82
	box.content_margin_right = 38
	box.content_margin_top = 13
	box.content_margin_bottom = 13
	_pill.add_stylebox_override("panel", box)
	_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pill)
	_words = UiTheme.label("", 28, Color.white)
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill.add_child(_words)
	_pill.connect("draw", self, "_draw_arrow")
	GameInput.connect("device_changed", self, "_say")
	_say(GameInput.using_gamepad)


func _say(_gamepad):
	_words.text = GameInput.hint("Tekan {A} untuk Memulai") if GameInput.using_gamepad else "Ketuk untuk Memulai"
	_pill.rect_size = Vector2.ZERO


func _draw_arrow():
	var y = _pill.rect_size.y * 0.5
	_pill.draw_colored_polygon(PoolVector2Array([Vector2(38, y - 18), Vector2(70, y), Vector2(38, y + 18)]), GOLD)


## Little rays left and right of the button.
func _draw():
	var grown = 0.5 + 0.5 * sin(_age * 3.4)
	for side in [-1.0, 1.0]:
		var from = rect_size * AT + Vector2(side * (_pill.rect_size.x * 0.5 + 16.0), 0)
		for turn in [-0.6, 0.0, 0.6]:
			var way = Vector2(cos(turn) * side, sin(turn))
			draw_line(from + way * (8.0 + grown * 5.0), from + way * (26.0 + grown * 10.0), Color(1, 1, 1, modulate.a), 6.0, true)


func _process(delta: float):
	_age += delta
	var pulse = 1.0 + 0.035 * sin(_age * 3.4)
	if leaving:
		_gone += delta
		pulse = 1.0 - 0.1 * sin(min(_gone / 0.16, 1.0) * PI)
		modulate.a = 1.0 - smoothstep(0.14, 0.5, _gone)
		if _gone > 0.5:
			queue_free()
	_pill.rect_pivot_offset = _pill.rect_size * 0.5
	_pill.rect_position = rect_size * AT - _pill.rect_size * 0.5
	_pill.rect_scale = Vector2.ONE * pulse
	update()


func _input(event):
	if leaving:
		if not event is InputEventMouseMotion:
			get_viewport().set_input_as_handled()
		return
	var pressed = event is InputEventKey and event.pressed and not event.echo
	for kind in [InputEventMouseButton, InputEventScreenTouch, InputEventJoypadButton]:
		pressed = pressed or event is kind and event.pressed
	if pressed:
		get_viewport().set_input_as_handled()
		if _age > REST:
			start()


func start():
	if leaving:
		return
	leaving = true
	var sound = AudioStreamPlayer.new()
	sound.stream = load("res://assets/audio/ding.wav")
	sound.volume_db = -6.0
	# It rings on while this screen goes.
	get_parent().add_child(sound)
	sound.connect("finished", sound, "queue_free")
	sound.play()
	emit_signal("started")
