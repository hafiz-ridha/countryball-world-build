extends Node
## Run in a window: LOOK="name:x,y,z,x,y,z;..." godot --path . res://tests/look.tscn -- ID
## Pictures from given eyes to given targets, into tests/output.


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "LookSaves"
	var from = OS.get_ticks_msec()
	var world = TestCountry.create()
	add_child(world)
	print("load %d ms" % (OS.get_ticks_msec() - from))
	while get_tree().paused:
		yield(get_tree(), "idle_frame")
	world.life.clock.set_time(1, float(OS.get_environment("HOUR")) if OS.has_environment("HOUR") else 9.5)
	world.life.clock.running = false
	world.life.weather.automatic = false
	world.life.weather.set_kind(OS.get_environment("WEATHER") if OS.has_environment("WEATHER") else "sunny", true)
	world.hud.visible = OS.has_environment("HUD")
	var camera = Camera.new()
	camera.far = 600.0
	camera.fov = 55.0
	add_child(camera)
	U.make_dir("res://tests/output")
	for part in OS.get_environment("LOOK").split(";", false):
		var n = part.split(":")[1].split_floats(",")
		camera.current = true
		camera.look_at_from_position(Vector3(n[0], n[1], n[2]), Vector3(n[3], n[4], n[5]), Vector3.UP)
		for i in 24:
			yield(get_tree(), "idle_frame")
		yield(VisualServer, "frame_post_draw")
		var picture = U.snap(get_viewport())
		picture.save_png("res://tests/output/%s_%s.png" % [TestCountry.id(), part.split(":")[0]])
		print("%s draws %d verts %d" % [part.split(":")[0], Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME)])
	get_tree().quit()
