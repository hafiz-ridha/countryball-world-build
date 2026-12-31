extends Node
## Run in a window: godot --path . res://tests/avatar_icons.tscn
## Makes assets/icons/avatars: every ready look on every flag, and every
## accessory and face part on a plain ball.

var _view
var _camera
var _ball
var _made = 0


func _ready():
	U.make_dir("res://assets/icons/avatars")
	_view = Viewport.new()
	_view.size = Vector2(320, 320)
	_view.own_world = true
	_view.transparent_bg = true
	_view.msaa = Viewport.MSAA_4X
	_view.render_target_update_mode = Viewport.UPDATE_ALWAYS
	add_child(_view)
	_camera = Camera.new()
	_camera.projection = Camera.PROJECTION_ORTHOGONAL
	_camera.far = 60.0
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0, 0, 0, 0)
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color.white
	environment.ambient_light_energy = 0.75
	_camera.environment = environment
	_view.add_child(_camera)
	_camera.current = true
	var light = DirectionalLight.new()
	light.rotation_degrees = Vector3(-45, 205, 0)
	light.light_energy = 0.5
	_view.add_child(light)
	_ball = CountryballVisual.new()
	_view.add_child(_ball)
	for country in Countries.all():
		var config = JsonData.load_dict(country["config"])
		_ball.set_flag(load(config["flag"]))
		for preset in AvatarLibrary.presets(country["id"]):
			yield(_take("%s_%s" % [country["id"], preset["id"]], AvatarLibrary.fitting(preset, config.get("rolls", true)), 0.45), "completed")
	var plain = ImageTexture.new()
	var cream = Image.new()
	cream.create(4, 4, false, Image.FORMAT_RGB8)
	cream.fill(Color("f0e4cf"))
	plain.create_from_image(cream)
	_ball.set_flag(plain)
	for choice in AccessoryLibrary.choices():
		var look = AvatarLibrary.PLAIN.duplicate(true)
		look["accessories"] = [{"type": choice[0], "color": choice[2]}]
		yield(_take("item_" + choice[0], look, 2.5 if choice[3] == "back" else 0.45), "completed")
	for part in [["eyes", FaceLibrary.EYES], ["brows", FaceLibrary.BROWS], ["cheeks", FaceLibrary.CHEEKS]]:
		for option in part[1]:
			var look = AvatarLibrary.PLAIN.duplicate(true)
			look[part[0]] = option[0]
			yield(_take("%s_%s" % [part[0], option[0]], look, 0.12, 1.45), "completed")
	print("%d avatar pictures" % _made)
	get_tree().quit()


func _take(name_now: String, look: Dictionary, turn: float, size = 2.35):
	AvatarLibrary.apply(_ball, look)
	_ball.rotation.y = turn
	var middle = Vector3(0, 0.62 if size < 2.0 else 0.95, 0)
	_camera.size = size
	_camera.look_at_from_position(middle + Vector3(0, 1.2, -8), middle, Vector3.UP)
	yield(get_tree(), "idle_frame")
	yield(VisualServer, "frame_post_draw")
	yield(VisualServer, "frame_post_draw")
	var picture = _view.get_texture().get_data()
	picture.flip_y()
	picture.resize(104, 104, Image.INTERPOLATE_LANCZOS)
	picture.save_png("res://assets/icons/avatars/%s.png" % name_now)
	_made += 1
