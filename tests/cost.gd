extends Node
## Run in a window: godot --path . res://tests/cost.tscn -- ID
## What each part of a world adds to the picture: draw calls and vertices.


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "LookSaves"
	# LEVEL=low|normal|high
	SaveManager.set_setting("graphics", OS.get_environment("LEVEL") if OS.has_environment("LEVEL") else "normal")
	var world = TestCountry.create()
	add_child(world)
	world.life.clock.set_time(1, 9.5)
	world.life.clock.running = false
	var camera = Camera.new()
	camera.far = 600.0
	camera.fov = 60.0
	add_child(camera)
	camera.current = true
	camera.look_at_from_position(Vector3(-30, 3.7, 10), Vector3(-20, 1.3, 0), Vector3.UP)
	while get_tree().paused:
		yield(get_tree(), "idle_frame")
	for _i in 20:
		yield(get_tree(), "idle_frame")
	var all = yield(_measure(), "completed")
	print("all %s" % [all])
	for part in ["terrain", "objects", "npcs", "traffic", "life", "hud"]:
		var node = world.get(part)
		if node is CanvasLayer:
			node.get_child(0).visible = false
		else:
			node.visible = false
		var now = yield(_measure(), "completed")
		print("%s: %d draws %d verts" % [part, all[0] - now[0], all[1] - now[1]])
		if node is CanvasLayer:
			node.get_child(0).visible = true
		else:
			node.visible = true
	world.daylight.shadows = false
	var now = yield(_measure(), "completed")
	print("shadows: %d draws %d verts" % [all[0] - now[0], all[1] - now[1]])
	var big = []
	for node in world.terrain.get_children():
		if node is MeshInstance and node.mesh != null:
			big.append([node.mesh.surface_get_array_len(0), node.name, node.mesh.get_aabb().size, 1])
		elif node is MultiMeshInstance:
			big.append([node.multimesh.mesh.surface_get_array_len(0) * node.multimesh.instance_count, node.name, node.multimesh.mesh.get_aabb().size, node.multimesh.instance_count])
	big.sort_custom(self, "_more")
	print("terrain parts ", big.slice(0, 11))
	var kinds = {}
	for object in world.objects.objects.values():
		var id = object.state["item"]
		if not kinds.has(id):
			kinds[id] = [0, object.model.mesh.surface_get_array_len(0)]
		kinds[id][0] += 1
	var list = []
	for id in kinds:
		list.append([kinds[id][0] * kinds[id][1], id, kinds[id][0], kinds[id][1]])
	list.sort_custom(self, "_more")
	for i in 14:
		print(list[i])
	get_tree().quit()


func _more(a, b):
	return a[0] > b[0]


func _measure():
	for _i in 4:
		yield(get_tree(), "idle_frame")
	yield(VisualServer, "frame_post_draw")
	return [Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME)]
