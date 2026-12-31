extends Node
## Run in a window: MODELS="id_school:#b5552f;..." godot --path . res://tests/sheet.tscn
## A picture of every named model in tests/output/sheet, and its measures.


func _ready():
	OS.vsync_enabled = false
	St.baking = OS.has_environment("FRESH")
	U.make_dir("res://tests/output/sheet")
	var view = Viewport.new()
	view.size = Vector2(400, 300)
	view.own_world = true
	view.msaa = Viewport.MSAA_4X
	view.render_target_v_flip = false
	view.render_target_update_mode = Viewport.UPDATE_ALWAYS
	add_child(view)
	var camera = Camera.new()
	camera.projection = Camera.PROJECTION_ORTHOGONAL
	camera.far = 300.0
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("a9c79a")
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color.white
	environment.ambient_light_energy = 0.7
	camera.environment = environment
	view.add_child(camera)
	camera.current = true
	var subject = MeshInstance.new()
	view.add_child(subject)
	var light = DirectionalLight.new()
	light.rotation_degrees = Vector3(-50, 25, 0)
	light.light_energy = 0.55
	view.add_child(light)
	for job in OS.get_environment("MODELS").split(";", false):
		var model = ModelLibrary.get_model(job.split(":")[0], Color(job.split(":")[1]))
		subject.mesh = model.mesh
		var bounds = model.mesh.get_aabb()
		var middle = bounds.position + bounds.size * 0.5
		camera.translation = middle + Vector3(0.6, 0.55, 1.0).normalized() * 120.0
		camera.look_at(middle, Vector3.UP)
		camera.size = max(bounds.size.length() * 0.86, 0.5)
		yield(get_tree(), "idle_frame")
		yield(VisualServer, "frame_post_draw")
		yield(VisualServer, "frame_post_draw")
		var picture = view.get_texture().get_data()
		picture.flip_y()
		picture.save_png("res://tests/output/sheet/%s.png" % job.split(":")[0])
		var p = bounds.position
		var e = bounds.end
		print("M %s x %.2f %.2f z %.2f %.2f y %.2f %.2f verts %d solids %d" % [job.split(":")[0], p.x, e.x, p.z, e.z, p.y, e.y, model.mesh.surface_get_array_len(0), model.solids.size()])
	get_tree().quit()
