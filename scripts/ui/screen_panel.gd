class_name ScreenPanel
extends Control
## A panel in the middle of the screen with a title and a way back. The base of
## the world manager, the album, the guide and the settings.

signal closed

var column
var head
var _note
var _title = ""


func _ready():
	theme = UiTheme.create()
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade = ColorRect.new()
	shade.color = Color(0.06, 0.1, 0.16, 0.6)
	shade.set_anchors_preset(Control.PRESET_WIDE)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_WIDE)
	add_child(center)
	var panel = PanelContainer.new()
	center.add_child(panel)
	column = VBoxContainer.new()
	column.add_constant_override("separation", 8)
	panel.add_child(column)
	head = HBoxContainer.new()
	column.add_child(head)
	var title = UiTheme.label(_title, 24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(UiTheme.button(U.t("Kembali") + " " + (GameInput.sign_of("B") if GameInput.using_gamepad else "[Esc]"), Cb.new(self, "close")))
	fill()
	_note = UiTheme.label("", 15, UiTheme.ACCENT)
	_note.autowrap = true
	column.add_child(_note)
	focus_first()


## Filled in by each screen.
func fill():
	pass


func say(text: String):
	_note.text = text


func focus_first():
	var all = U.buttons(column)
	for button in all:
		if button.get_parent() != head and not button.disabled and button.is_visible_in_tree():
			button.grab_focus()
			return
	all[0].grab_focus()


func close():
	emit_signal("closed")


func _input(event):
	# The engine calls this after the _input of the screen itself, which may
	# have gone back one step already.
	if get_tree() == null or get_tree().is_input_handled():
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("build_cancel"):
		get_viewport().set_input_as_handled()
		close()
