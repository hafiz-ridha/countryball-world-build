class_name ChoiceBox
extends Control
## A question with a few large buttons, over any other screen. B always means
## "leave it as it is". Says `picked` once, with "" for that.

signal picked(value)

var _words = ""
var _options = []
var _first = 0
var buttons = []


## `options` are [label, value]; `first` is the one in hand at the start.
func _init(words: String, options: Array, first = 0):
	_words = words
	_options = options
	_first = first


func _ready():
	theme = UiTheme.create()
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade = ColorRect.new()
	shade.color = Color(0.05, 0.1, 0.16, 0.7)
	shade.set_anchors_preset(Control.PRESET_WIDE)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_WIDE)
	add_child(center)
	var panel = PanelContainer.new()
	center.add_child(panel)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 10)
	panel.add_child(column)
	var text = UiTheme.label(_words, 20)
	text.autowrap = true
	text.rect_min_size.x = 520
	column.add_child(text)
	for option in _options:
		var button = UiTheme.button(option[0], Cb.new(self, "_pick", [option[1]]))
		button.add_font_override("font", U.font(21))
		button.align = Button.ALIGN_LEFT
		button.rect_min_size = Vector2(520, 58)
		buttons.append(button)
		column.add_child(button)
	column.add_child(UiTheme.label(GameInput.hint("{Up}{Down} pilih   {A} ya, yang ini   {B} batal") if GameInput.using_gamepad else "Enter: pilih   Esc: batal", 15))
	# The focus never leaves the box.
	for i in buttons.size():
		var here = NodePath(".")
		var before = buttons[i].get_path_to(buttons[posmod(i - 1, buttons.size())])
		var after = buttons[i].get_path_to(buttons[(i + 1) % buttons.size()])
		buttons[i].focus_neighbour_left = here
		buttons[i].focus_neighbour_right = here
		buttons[i].focus_neighbour_top = before
		buttons[i].focus_neighbour_bottom = after
		buttons[i].focus_previous = before
		buttons[i].focus_next = after
	buttons[_first].grab_focus()


func _pick(value):
	if is_queued_for_deletion():
		return
	queue_free()
	emit_signal("picked", value)


func _input(event):
	if is_queued_for_deletion():
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("build_cancel"):
		get_viewport().set_input_as_handled()
		_pick("")
		return
	# Nothing behind the question answers to a button.
	for action in ["menu_prev", "menu_next", "menu_delete", "menu_more"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
