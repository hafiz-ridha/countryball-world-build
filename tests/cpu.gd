extends Node
## Run in a window: godot --path . res://tests/cpu.tscn -- ID
## Time between frames in a running world: a fresh one, standing and walking.
func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "CpuSaves%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	var world = TestCountry.create()
	world.pause_mode = PAUSE_MODE_STOP
	add_child(world)
	while get_tree().paused or not world._built:
		yield(get_tree(), "idle_frame")
	for i in 200:
		yield(get_tree(), "idle_frame")
	for part in ["stand", "walk"]:
		if part == "walk":
			Input.action_press("move_forward")
		var times = []
		var last = OS.get_ticks_usec()
		var from = last
		while last - from < 12000000:
			yield(get_tree(), "idle_frame")
			var now = OS.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
		var sum = 0.0
		for t in times:
			sum += t
		var long = 0
		for t in times:
			long += int(t > 12.0)
		times.sort()
		print("RESULT %s %s mean %.2f p50 %.2f p95 %.2f p99 %.2f max %.1f ms, over 12 ms: %d of %d | draws %d objects %d" % [TestCountry.id(), part, sum / times.size(), times[times.size() / 2], times[int(times.size() * 0.95)], times[int(times.size() * 0.99)], times[-1], long, times.size(), Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME), world.objects.objects.size()])
	Input.action_release("move_forward")
	get_tree().quit()
