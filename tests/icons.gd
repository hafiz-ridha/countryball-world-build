extends Node
## Run in a window: godot --path . res://tests/icons.tscn [-- food ID JP ..]
## Draws assets/icons/sheets: one sheet with a small picture of every item of a
## country, and one with all food and what goes into it.

var _view
var _camera
var _subject


func _ready():
	OS.vsync_enabled = false
	U.make_dir(ItemIcons.FOLDER)
	_view = Viewport.new()
	_view.size = ItemIcons.SIZE * 4.0
	_view.own_world = true
	_view.transparent_bg = true
	_view.msaa = Viewport.MSAA_4X
	_view.render_target_v_flip = false
	_view.render_target_update_mode = Viewport.UPDATE_ALWAYS
	add_child(_view)
	_camera = Camera.new()
	_camera.projection = Camera.PROJECTION_ORTHOGONAL
	_camera.far = 200.0
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0, 0, 0, 0)
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color.white
	environment.ambient_light_energy = 0.72
	_camera.environment = environment
	_view.add_child(_camera)
	_camera.current = true
	_subject = MeshInstance.new()
	_view.add_child(_subject)
	var light = DirectionalLight.new()
	light.rotation_degrees = Vector3(-50, 25, 0)
	light.light_energy = 0.55
	_view.add_child(light)
	var only = OS.get_cmdline_args()
	var names = []
	for a in only:
		if a.length() == 2 or a == "food":
			names.append(a)
	if names.empty() or "food" in names:
		var jobs = []
		for dish in Foods.book()["foods"]:
			if not dish.begins_with("need_"):
				jobs.append([dish, "food_" + dish])
		for need in Foods.book()["needs"]:
			jobs.append(["need_" + need, "need_" + need])
		for job in jobs:
			job[1] = ModelLibrary.get_model(job[1], Color.white).mesh
		yield(_draw("food", jobs), "completed")
	for country in Countries.all():
		if not names.empty() and not (country["id"] in names):
			continue
		var config = JsonData.load_dict(country["config"])
		var catalog = BuildCatalog.new(config["catalog"])
		St.road_network_keeps_right = config.get("drives_on", "left") == "right"
		var landmark = JsonData.load_dict(config["landmark"])
		catalog.items[landmark["id"]] = landmark["item"]
		var jobs = []
		for id in catalog.items:
			jobs.append([id, catalog.model(id, 0).mesh])
		yield(_draw(country["id"], jobs), "completed")
	get_tree().quit()


func _draw(sheet: String, jobs: Array):
	var small = ItemIcons.SIZE
	var rows = int(ceil(jobs.size() / float(ItemIcons.COLUMNS)))
	var all = Image.new()
	all.create(int(small.x) * ItemIcons.COLUMNS, int(small.y) * rows, false, Image.FORMAT_RGBA8)
	var places = {}
	for i in jobs.size():
		var mesh = jobs[i][1]
		_subject.mesh = mesh
		var bounds = mesh.get_aabb()
		var center = bounds.position + bounds.size * 0.5
		_camera.translation = center + Vector3(0.6, 0.9 if sheet == "food" else 0.55, 1.0).normalized() * 90.0
		_camera.look_at(center, Vector3.UP)
		_camera.size = _reach(bounds, center)
		yield(get_tree(), "idle_frame")
		yield(VisualServer, "frame_post_draw")
		yield(VisualServer, "frame_post_draw")
		var picture = _view.get_texture().get_data()
		picture.flip_y()
		picture.convert(Image.FORMAT_RGBA8)
		picture.resize(int(small.x), int(small.y), Image.INTERPOLATE_LANCZOS)
		all.blit_rect(picture, Rect2(Vector2.ZERO, small), Vector2(i % ItemIcons.COLUMNS, i / ItemIcons.COLUMNS) * small)
		places[jobs[i][0]] = i
	all.save_png(ItemIcons.FOLDER + sheet + ".png")
	var file = File.new()
	file.open(ItemIcons.FOLDER + sheet + ".json", File.WRITE)
	file.store_string(JSON.print(places))
	file.close()
	print("%s %d" % [sheet, jobs.size()])


## Height of the picture that just holds the box.
func _reach(bounds: AABB, center: Vector3):
	var to_view = _camera.transform.basis.transposed()
	var most = Vector2.ZERO
	for i in 8:
		var corner = to_view.xform(bounds.get_endpoint(i) - center)
		most.x = max(most.x, abs(corner.x))
		most.y = max(most.y, abs(corner.y))
	return max(most.y, most.x * 0.75) * 2.1
