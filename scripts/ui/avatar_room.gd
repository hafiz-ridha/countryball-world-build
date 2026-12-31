class_name AvatarRoom
extends Control
## The wardrobe of the main menu: the ball of the chosen country on a small
## stage. It offers the wardrobe what a world would offer it.

signal closed

class Body extends Spatial:
	var visual
	var can_roll = true

class Rig extends Reference:
	var yaw = 0.0
	var pitch = 0.0
	var distance = 4.4
	var target
	var aside = 0.0

var config = {}
var player
var player2
var camera_rig = Rig.new()
var hud = self
var _look = {}
var _camera
var _country = {}


func _init(country: Dictionary):
	_country = country


func _ready():
	theme = UiTheme.create()
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	config = JsonData.load_dict(_country["config"])
	var frame = ViewportContainer.new()
	frame.stretch = true
	frame.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	var view = Viewport.new()
	view.own_world = true
	view.msaa = Viewport.MSAA_2X
	view.gui_disable_input = true
	view.size = get_viewport_rect().size
	frame.add_child(view)
	_camera = Camera.new()
	_camera.fov = 50.0
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("bfe0ea")
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color("fff4e2")
	environment.ambient_light_energy = 0.7
	_camera.environment = environment
	view.add_child(_camera)
	_camera.current = true
	var sun = DirectionalLight.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.55
	view.add_child(sun)
	var k = MeshKit.new()
	k.cylinder(Vector3(0, -0.5, 0), 9.0, 9.0, 0.3, 32, Color("8fc27a"))
	k.cylinder(Vector3(0, -0.22, 0), 1.9, 1.8, 0.12, 28, Color("d9b86a"))
	k.cylinder(Vector3(0, -0.1, 0), 1.7, 1.6, 0.1, 28, Color("fff3dc"))
	for i in 9:
		var a = TAU * i / 9.0 + 0.2
		var at = Vector3(cos(a) * 6.0, -0.2, sin(a) * 6.0)
		k.cylinder(at, 0.14, 0.12, 0.9, 7, Color("7a5a3a"))
		k.cylinder(at + Vector3(0, 0.8, 0), 0.95, 0.12, 1.7, 9, Color("4f9a45") if i % 2 else Color("6fb04f"))
	var stage = MeshInstance.new()
	stage.mesh = k.commit()
	view.add_child(stage)
	player = Body.new()
	player.can_roll = config.get("rolls", true)
	view.add_child(player)
	player.visual = CountryballVisual.new()
	player.visual.set_flag(load(config["flag"]))
	player.visual.upright = not player.can_roll
	player.visual.rotation.y = PI
	player.add_child(player.visual)
	_look = _saved_look()
	AvatarLibrary.apply(player.visual, _look)
	var wardrobe = Wardrobe.new(self)
	wardrobe.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	wardrobe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wardrobe)
	player.visual.play_emote("greet")
	_place(1.0)


## What waits to be put on, otherwise what is worn in the last world.
func _saved_look():
	var waiting = SaveManager.load_settings().get("next_looks")
	if typeof(waiting) == TYPE_DICTIONARY and waiting.has(_country["id"]):
		return AvatarLibrary.fitting(waiting[_country["id"]], player.can_roll)
	var data = SaveManager.load_world(_country["id"], SaveManager.last_slot(_country["id"]))
	return AvatarLibrary.fitting(data.get("player", {}), player.can_roll)


func look_of(_second = false):
	return _look


func wear(look: Dictionary, _second = false):
	_look = AvatarLibrary.fitting(look, player.can_roll)
	AvatarLibrary.apply(player.visual, _look)


func close_overlay():
	var waiting = SaveManager.load_settings().get("next_looks", {})
	waiting = waiting.duplicate() if typeof(waiting) == TYPE_DICTIONARY else {}
	waiting[_country["id"]] = _look
	SaveManager.set_setting("next_looks", waiting)
	emit_signal("closed")


func _process(delta: float):
	var look = GameInput.look_vector() * delta * 2.4
	camera_rig.yaw -= look.x
	camera_rig.pitch = clamp(camera_rig.pitch - look.y, deg2rad(-60.0), deg2rad(4.0))
	camera_rig.distance = clamp(camera_rig.distance * (1.0 + (Input.get_action_strength("zoom_out") - Input.get_action_strength("zoom_in")) * delta), 2.6, 7.0)
	player.visual.animate(delta, 0.0, false, true)
	_place(1.0 - exp(-10.0 * delta))


func _place(weight: float):
	var turn = Basis(Vector3.UP, camera_rig.yaw) * Basis(Vector3.RIGHT, camera_rig.pitch)
	var middle = Vector3(0, 0.75, 0)
	var goal = Transform(turn, middle + turn * Vector3(0, 0, camera_rig.distance))
	_camera.transform = _camera.transform.interpolate_with(goal, weight)
	_camera.h_offset = -camera_rig.aside


func _gui_input(event):
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(BUTTON_LEFT):
		camera_rig.yaw -= event.relative.x * 0.006
