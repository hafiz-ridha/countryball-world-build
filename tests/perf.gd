extends Node
## Run: godot --path . res://tests/perf.tscn -- ID
## Times loading and frames, with parts switched off one after another.

var world


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "PerfSaves"
	# LEVEL=low|normal|high
	SaveManager.set_setting("graphics", OS.get_environment("LEVEL") if OS.has_environment("LEVEL") else "normal")
	var from = OS.get_ticks_usec()
	world = TestCountry.create()
	add_child(world)
	print("%s load %d ms" % [TestCountry.id(), (OS.get_ticks_usec() - from) / 1000])
	yield(_measure("everything"), "completed")
	from = OS.get_ticks_usec()
	world.npcs.nav.rebuild(world.objects)
	print("nav rebuild %.1f ms" % ((OS.get_ticks_usec() - from) / 1000.0))
	from = OS.get_ticks_usec()
	world.npcs.nav.path(Vector3(-25, 0, 20), Vector3(25, 0, -20))
	print("path %.2f ms" % ((OS.get_ticks_usec() - from) / 1000.0))
	from = OS.get_ticks_usec()
	world.save(true)
	print("save %.1f ms" % ((OS.get_ticks_usec() - from) / 1000.0))
	var state = world.objects.objects.values()[0].state
	from = OS.get_ticks_usec()
	world.objects.problem_with(state, 1)
	print("placement check %.2f ms" % ((OS.get_ticks_usec() - from) / 1000.0))
	from = OS.get_ticks_usec()
	world.traffic._refresh()
	print("traffic refresh %.1f ms" % ((OS.get_ticks_usec() - from) / 1000.0))
	from = OS.get_ticks_usec()
	world.daylight.apply(world.life.clock.hour, world.life.weather)
	print("daylight %.2f ms" % ((OS.get_ticks_usec() - from) / 1000.0))
	yield(_measure("everything again"), "completed")
	for brain in world.npcs.brains:
		brain.set_physics_process(false)
		brain.character.move_intent = Vector3.ZERO
	yield(_measure("without brains"), "completed")
	for brain in world.npcs.brains:
		brain.character.set_physics_process(false)
	yield(_measure("without resident bodies"), "completed")
	for part in [["residents", world.npcs], ["traffic", world.traffic], ["living", world.life], ["hud", world.hud], ["builder", world.builder], ["daylight", world.daylight]]:
		_stop(part[1])
		yield(_measure("without " + part[0]), "completed")
	world.set_process(false)
	world.set_physics_process(false)
	yield(_measure("without the world itself"), "completed")
	get_tree().quit()


func _stop(node):
	for f in ["set_process", "set_physics_process"]:
		node.call(f, false)
	for child in node.get_children():
		_stop(child)


func _measure(label: String):
	for i in 20:
		yield(get_tree(), "idle_frame")
	var times = []
	var draws = 0
	for i in 500:
		var from = OS.get_ticks_usec()
		yield(get_tree(), "idle_frame")
		if OS.get_ticks_usec() - from > 8000:
			print("   slow frame %d: %.1f ms" % [i, (OS.get_ticks_usec() - from) / 1000.0])
		times.append((OS.get_ticks_usec() - from) / 1000.0)
		draws = max(draws, Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME))
	times.sort()
	var sum = 0.0
	for t in times:
		sum += t
	print("%-26s mean %.2f  median %.2f  90%% %.2f  99%% %.2f  max %.2f  draws %d" % [label, sum / 500, times[250], times[450], times[495], times[499], draws])
