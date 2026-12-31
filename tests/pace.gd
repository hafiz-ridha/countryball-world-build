extends Node
## How long a frame takes while standing, walking, driving, riding and flying.
##   godot --no-window --fixed-fps 60 --path . res://tests/pace.tscn -- ID

var world


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestPace%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(3)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	world.life.weather.automatic = false
	for i in 200:
		yield(get_tree(), "physics_frame")
	yield(_time("standing"), "completed")
	Input.action_press("move_left")
	yield(_time("walking"), "completed")
	Input.action_release("move_left")
	for object in world.objects.objects.values():
		if world.objects_catalog().items[object.state["item"]].has("drive"):
			world.pastimes.start(object)
			break
	yield(_time("sitting in a car"), "completed")
	Input.action_press("zoom_in")
	yield(_time("driving"), "completed")
	Input.action_press("move_left")
	yield(_time("driving in circles"), "completed")
	get_tree().quit()


func _time(what):
	var began = OS.get_ticks_usec()
	var worst = 0
	var last = began
	for i in 300:
		yield(get_tree(), "physics_frame")
		var now = OS.get_ticks_usec()
		worst = max(worst, now - last)
		last = now
	print("%-20s %.2f ms a frame, worst %.1f" % [what, (last - began) / 300000.0, worst / 1000.0])
