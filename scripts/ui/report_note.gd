class_name ReportNote
extends CanvasLayer
## What the last run wrote before it closed by itself. Any button, key, click
## or tap puts it away, and it does not come back.

signal closed

## So that the press that opened the game does not close it unread.
const REST = 0.6

var _age: float = 0.0


func _ready():
	layer = 95
	pause_mode = Node.PAUSE_MODE_PROCESS
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_WIDE)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel = PanelContainer.new()
	panel.theme = UiTheme.create()
	center.add_child(panel)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 12)
	panel.add_child(column)
	column.add_child(UiTheme.label(Guard.report(), 18))
	var button = UiTheme.button(U.t("Tutup") + " " + (GameInput.sign_of("B") if GameInput.using_gamepad else "[Esc]"), Cb.new(self, "close"))
	button.focus_mode = Control.FOCUS_NONE
	button.rect_min_size.y = 48
	column.add_child(button)


func _process(delta: float):
	_age += delta


func _input(event):
	var pressed = (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch) and event.is_pressed() and not event.is_echo()
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if _age > REST:
		close()


func close():
	if is_queued_for_deletion():
		return
	Guard.stopped_at = ""
	emit_signal("closed")
	queue_free()
