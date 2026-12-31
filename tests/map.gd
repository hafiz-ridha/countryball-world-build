extends Node
## The little map: land, town, places, sizes and the button that folds it.
##   godot --no-window --path . res://tests/map.tscn -- JP [shots]

var failures = 0
var world


func check(fine, what):
	failures += int(not fine)
	if not fine or "shots" in OS.get_cmdline_args():
		print("%s  %s" % ["ok  " if fine else "FAIL", what])


func _press(action):
	var event = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	for i in 4:
		yield(get_tree(), "idle_frame")


func _shot(what):
	if "shots" in OS.get_cmdline_args():
		for i in 3:
			yield(get_tree(), "idle_frame")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/map_%s_%s.png" % [world.config["id"], what])
	yield(get_tree(), "idle_frame")


func _ready():
	SaveManager.root = "TestMap%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	var map = world.hud.map
	map.set_state("small", false)
	var slowest = 0
	var frames = 0
	while map._land == null and frames < 900:
		frames += 1
		var before = OS.get_ticks_usec()
		map._paint_land()
		slowest = max(slowest, OS.get_ticks_usec() - before)
		yield(get_tree(), "idle_frame")
	check(map._land != null, "the land is painted")
	var before = OS.get_ticks_usec()
	map._paint_town()
	var town = OS.get_ticks_usec() - before
	print("      %s: land %d frames, %.1f ms at most; town %.1f ms; %d places" % [world.config["id"], frames, slowest / 1000.0, town / 1000.0, map._marks.size()])
	check(map._marks.size() >= 5, "there are places to find")
	check(world.landmarks.uid == 0 or map._marks[0]["landmark"], "the landmark is one of them")
	for mark in map._marks:
		check(mark["icon"] != null, "a picture for %s" % mark["name"])
	yield(_shot("small"), "completed")
	yield(_press("map"), "completed")
	check(map.state == "large", "the button makes it large (%s)" % map.state)
	yield(_shot("large"), "completed")
	yield(_press("map"), "completed")
	check(map.state == "folded" and map._button.visible and not map._fold.visible, "then folds it")
	yield(_shot("folded"), "completed")
	map._button.emit_signal("pressed")
	check(map.state == "small", "and a click opens it")
	map._fold.emit_signal("pressed")
	check(map.state == "folded" and SaveManager.load_settings().get("minimap") == "folded", "a click folds it, and that is kept")
	yield(_press("map"), "completed")
	# Something new shows on it.
	var old = map._dirty
	map._dirty = false
	world.objects.emit_signal("changed")
	check(map._dirty, "a change paints the town again")
	world.set_building(true)
	yield(_shot("build"), "completed")
	check(map.visible, "still there while building")
	yield(_press("map"), "completed")
	check(map.state == "small", "whose keys it leaves alone")
	world.set_building(false)
	print("%s map: %d failed" % [world.config["id"], failures])
	get_tree().quit(failures)
