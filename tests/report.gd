extends Node
## The note about a run that closed by itself can be put away on the globe:
##   godot --no-window --path . res://tests/report.tscn [-- shots]

var failures = 0
var globe


func check(fine, what):
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", what])


func notes():
	var count = 0
	for child in globe.get_children():
		count += int(child is ReportNote and not child.is_queued_for_deletion())
	return count


func _wait(seconds):
	yield(get_tree().create_timer(seconds), "timeout")


func _press(event):
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	yield(_wait(0.2), "completed")


func _ready():
	SaveManager.root = "TestReport"
	var pad = InputEventJoypadButton.new()
	pad.button_index = 1
	var key = InputEventKey.new()
	key.scancode = KEY_ESCAPE
	var tap = InputEventScreenTouch.new()
	tap.position = Vector2(300, 300)
	var click = InputEventMouseButton.new()
	click.button_index = BUTTON_LEFT
	click.position = Vector2(640, 420)
	for one in [["a button", pad], ["a key", key], ["a tap", tap], ["a click", click]]:
		St.globe__title_seen = false
		Guard.stopped_at = "muat penduduk"
		Guard._lines = ["masuk JP, versi 3.0.1", "- layar muat", "- muat terrain.gd", "- muat penduduk"]
		globe = load(Countries.GLOBE).instance()
		add_child(globe)
		yield(_wait(0.2), "completed")
		check(notes() == 1, "the note is there")
		yield(_press(one[1].duplicate()), "completed")
		check(notes() == 1, "it cannot be missed by a press that comes at once")
		yield(_wait(0.6), "completed")
		if "shots" in OS.get_cmdline_args() and one[1] == pad:
			U.snap(get_viewport()).save_png("res://tests/output/report.png")
		yield(_press(one[1].duplicate()), "completed")
		check(notes() == 0 and Guard.stopped_at == "", "%s puts it away" % one[0])
		check(globe._title.visible and globe._title._screen == null, "and the main menu is as it was")
		globe.queue_free()
		yield(_wait(0.1), "completed")
		globe = load(Countries.GLOBE).instance()
		add_child(globe)
		yield(_wait(0.1), "completed")
		check(notes() == 0, "it does not come back")
		globe.queue_free()
		yield(_wait(0.1), "completed")
	print("report: %d failed" % failures)
	get_tree().quit(failures)
