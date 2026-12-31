extends Node
## Run windowed: godot --disable-vsync --path . res://tests/stress.tscn
## Frame time with the starter village and with the object limit reached.


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "ShotSaves"
	var world = TestCountry.create()
	add_child(world)
	yield(get_tree().create_timer(1.5), "timeout")
	var co1 = _measure("starter", world)
	if co1 is GDScriptFunctionState:
		co1 = yield(co1, "completed")
	world.life.clock.set_time(1, 20.0)
	world.life.weather.automatic = false
	yield(get_tree().create_timer(2.0), "timeout")
	var co2 = _measure("festival night", world)
	if co2 is GDScriptFunctionState:
		co2 = yield(co2, "completed")
	world.life.weather.set_kind("rain", true)
	yield(get_tree().create_timer(1.0), "timeout")
	var co3 = _measure("rain", world)
	if co3 is GDScriptFunctionState:
		co3 = yield(co3, "completed")
	var ids: Array = world.objects.catalog.items.keys()
	var entries = []
	for i in world.objects.max_objects:
		entries.append(WorldObjects.make_state(ids[i % ids.size()], Vector3(-38 + (i % 20) * 4, 0, -26 + (i / 20) * 2.7), 0, i % 3))
	world.objects.load_from(entries)
	world.set_building(true)
	world.camera_rig.distance = 50.0
	world.builder.choose_item(world.objects.catalog.items.keys()[0])
	yield(get_tree().create_timer(1.0), "timeout")
	var co4 = _measure("limit, building", world)
	if co4 is GDScriptFunctionState:
		co4 = yield(co4, "completed")
	get_tree().quit()


func _measure(label: String, world):
	var start = Time.get_ticks_usec()
	for i in 200:
		yield(get_tree(), "idle_frame")
	print("%s: %d objects, %.2f ms/frame, %d draw calls" % [label, world.objects.objects.size(),
			(Time.get_ticks_usec() - start) / 200000.0,
			Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME)])
